import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static final String baseUrl = kDebugMode && Platform.isAndroid 
    ? 'http://10.0.2.2:5000/api' 
    : 'http://127.0.0.1:5000/api';

  static void init() {
    debugPrint('🚀 [ApiClient] Initialized with Base URL: $baseUrl');
  }
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    validateStatus: (status) => true, // Allow UI to handle all status codes
  ));

  static const _storage = FlutterSecureStorage();

  static Dio get dio {
    _dio.interceptors.clear();
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 403) {
          // SECURITY ALERT: Token reuse likely detected by backend
          // Force clear all session data immediately
          await _storage.deleteAll();
          debugPrint('🚨 SECURITY ALERT: Session invalidated by backend (Possible token reuse)');
          return handler.next(e);
        }

        if (e.response?.statusCode == 401) {
          // Attempt silent refresh
          final refreshToken = await _storage.read(key: 'refresh_token');
          if (refreshToken != null) {
            try {
              // Note: Use a clean Dio instance for refresh to avoid infinite loops
              final res = await Dio().post('$baseUrl/auth/refresh', data: {
                'refreshToken': refreshToken,
              });

              if (res.statusCode == 200) {
                final newToken = res.data['token'];
                final newRefreshToken = res.data['refreshToken'];

                await _storage.write(key: 'auth_token', value: newToken);
                await _storage.write(key: 'refresh_token', value: newRefreshToken);

                // Retry original request
                e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
                final response = await Dio().fetch(e.requestOptions);
                return handler.resolve(response);
              }
            } catch (refreshErr) {
              // Refresh failed - possible reuse or expired. Logout.
              await _storage.deleteAll();
              debugPrint('Refresh Error: $refreshErr. Session cleared.');
            }
          }
        }
        return handler.next(e);
      },

    ));
    return _dio;
  }

  // Simplified wrappers for migration
  static Future<Response> get(String endpoint) async => await dio.get(endpoint);
  static Future<Response> post(String endpoint, dynamic body) async => await dio.post(endpoint, data: body);
  static Future<Response> put(String endpoint, dynamic body) async => await dio.put(endpoint, data: body);
  static Future<Response> patch(String endpoint, dynamic body) async => await dio.patch(endpoint, data: body);
}


