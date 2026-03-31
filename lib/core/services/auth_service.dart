import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';
import '../models/user_session.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();

  static Future<(UserSession?, String?)> login(String email, String password) async {
    try {
      final res = await ApiClient.post('/auth/login', {
        'email': email,
        'password': password,
      });

      if (res.statusCode == 200) {
        final data = res.data;
        await _storage.write(key: 'auth_token', value: data['token']);
        await _storage.write(key: 'refresh_token', value: data['refreshToken']);
        await _storage.write(key: 'auth_id', value: data['_id']);
        await _storage.write(key: 'auth_role', value: data['role']);
        await _storage.write(key: 'auth_name', value: data['name']);
        
        final session = UserSession(
          id: data['_id'],
          role: data['role'],
          name: data['name'] ?? 'User',
          patientName: data['role'] == 'patient' ? data['name'] : 'Linked Patient',
          linkedPatientId: data['linkedPatientId'],
          linkedCaregiverId: data['linkedCaregiverId'],
          emergencyContacts: (data['emergencyContacts'] as List?)
                ?.map((c) => EmergencyContact.fromJson(c))
                .toList() ??
            [],
        );
        return (session, null);
      } else {
        return (null, (res.data['message'] as String?) ?? 'Invalid credentials');
      }
    } catch (e) {
      debugPrint('Auth Error: $e');
      return (null, 'Connection error. Check your internet or server.');
    }
  }

  static Future<(UserSession?, String?)> register(String name, String email, String password, String role) async {
    try {
      final res = await ApiClient.post('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      });

      if (res.statusCode == 201) {
        final data = res.data;
        await _storage.write(key: 'auth_token', value: data['token']);
        await _storage.write(key: 'refresh_token', value: data['refreshToken']);
        await _storage.write(key: 'auth_id', value: data['_id']);
        await _storage.write(key: 'auth_role', value: data['role']);
        await _storage.write(key: 'auth_name', value: data['name']);
        
        final session = UserSession(
          id: data['_id'],
          role: data['role'],
          name: data['name'],
          patientName: data['role'] == 'patient' ? data['name'] : 'Linked Patient',
        );
        return (session, null);
      } else {
        return (null, (res.data['message'] as String?) ?? 'Registration failed');
      }
    } catch (e) {
      debugPrint('Registration Error: $e');
      return (null, 'Server unreachable. Please try again later.');
    }
  }


  static Future<UserSession?> getLocalSession() async {
    final token = await _storage.read(key: 'auth_token');
    final id = await _storage.read(key: 'auth_id');
    final role = await _storage.read(key: 'auth_role');
    final name = await _storage.read(key: 'auth_name');

    if (token != null && id != null && role != null && name != null) {
      return UserSession(
        id: id,
        role: role,
        name: name,
        patientName: role == 'patient' ? name : 'Linked Patient',
      );
    }
    return null;
  }

  static Future<void> logout() async {
    await _storage.deleteAll();
  }

  static Future<Map<String, dynamic>?> updateSafeZone(double radius) async {
    try {
      final res = await ApiClient.put('/auth/safezone', {
        'radius': radius,
      });

      if (res.statusCode == 200) {
        return res.data;
      }
    } catch (e) {
      debugPrint('Safe Zone Update Error: $e');
    }
    return null;
  }
}


