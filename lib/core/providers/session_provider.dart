import 'package:flutter/material.dart';
import '../models/user_session.dart';
import '../services/auth_service.dart';
import '../services/activity_service.dart';
import '../services/socket_service.dart';
import '../services/sensor_service.dart';
import '../services/location_service.dart';


class SessionProvider extends ChangeNotifier {
  UserSession? _session;
  bool _isLoading = true;

  UserSession? get session => _session;
  bool get isLoggedIn => _session != null;
  bool get isPatient => _session?.isPatient ?? false;
  bool get isCaregiver => _session?.isCaregiver ?? false;
  bool get isLoading => _isLoading;

  SessionProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    _session = await AuthService.getLocalSession();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    _session = await AuthService.login(email, password);
    
    _isLoading = false;
    notifyListeners();

    if (_session != null) {
      if (_session!.isPatient) {
        await ActivityService.updateActivity('Logged in');
        
        // Start Real-world Intelligence Monitoring
        SensorService().startMonitoring();
        
        // Start Geo-fencing if safe zone exists (Mock fallback for MVP)
        LocationService().startMonitoring(12.9716, 77.5946, radius: 500); 
      }
      // Initialize Real-time synchronization
      SocketService().init(_session!.id);
    }
    return _session != null;
  }

  Future<void> markActive(String action) async {
    if (_session == null) return;
    _session!.lastActiveAt = DateTime.now();
    if (action.isNotEmpty) {
      _session!.lastCompletedTask = action;
    }
    notifyListeners();

    if (_session!.isPatient) {
      await ActivityService.updateActivity(action);
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    _session = null;
    notifyListeners();
  }


  Future<bool> updateSafeZone(double radius) async {
    final res = await AuthService.updateSafeZone(radius);
    if (res != null) {
      notifyListeners();
      return true;
    }
    return false;
  }
}

