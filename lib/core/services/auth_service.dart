import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';
import '../models/user_session.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();

  static Future<UserSession?> login(String email, String password) async {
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
        
        return UserSession(
          id: data['_id'],
          role: data['role'],
          name: data['name'],
          patientName: data['role'] == 'patient' ? data['name'] : 'Linked Patient',
        );
      }
    } catch (e) {
      print('Auth Error: $e');
    }
    return null;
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
      print('Safe Zone Update Error: $e');
    }
    return null;
  }
}


