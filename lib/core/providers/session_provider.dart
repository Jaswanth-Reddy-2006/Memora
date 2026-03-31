import 'package:flutter/material.dart';
import '../models/user_session.dart';
import '../services/auth_service.dart';
import '../services/activity_service.dart';
import '../services/socket_service.dart';
import '../services/sensor_service.dart';
import '../services/location_service.dart';


import '../services/pairing_service.dart';
import '../services/profile_service.dart';
import '../models/patient_profile.dart';

class SessionProvider extends ChangeNotifier {
  UserSession? _session;
  PatientProfileModel? _profile;
  bool _isLoading = true;
  String? _lastError;

  UserSession? get session => _session;
  PatientProfileModel? get profile => _profile;
  bool get isLoggedIn => _session != null;
  bool get isPatient => _session?.isPatient ?? false;
  bool get isCaregiver => _session?.isCaregiver ?? false;
  bool get isLinked => (_session?.linkedPatientId != null || _session?.linkedCaregiverId != null);
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  SessionProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    _session = await AuthService.getLocalSession();
    if (_session != null) {
      await refreshLinkStatus();
      if (isPatient) {
        _profile = await ProfileService.getProfile(_session!.id);
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshLinkStatus() async {
    if (_session == null) return;
    final status = await PairingService.getLinkStatus();
    if (status != null && status['linked'] == true) {
      final linkedUser = status['linkedUser'];
      if (isPatient) {
        _session = UserSession(
          id: _session!.id,
          role: _session!.role,
          name: _session!.name,
          patientName: _session!.name,
          linkedCaregiverId: linkedUser['_id'],
          emergencyContacts: (linkedUser['emergencyContacts'] as List?)
                ?.map((c) => EmergencyContact.fromJson(c))
                .toList() ??
            [],
          lastActiveAt: _session!.lastActiveAt,
          lastCompletedTask: _session!.lastCompletedTask,
        );
      } else {
        _session = UserSession(
          id: _session!.id,
          role: _session!.role,
          name: _session!.name,
          patientName: linkedUser['name'],
          linkedPatientId: linkedUser['_id'],
          emergencyContacts: (linkedUser['emergencyContacts'] as List?)
                ?.map((c) => EmergencyContact.fromJson(c))
                .toList() ??
            [],
          lastActiveAt: _session!.lastActiveAt,
          lastCompletedTask: _session!.lastCompletedTask,
        );
      }
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final (session, error) = await AuthService.login(email, password);
    _session = session;
    _lastError = error;
    
    _isLoading = false;
    notifyListeners();

    if (_session != null) {
      if (_session!.isPatient) {
        await ActivityService.updateActivity('Logged in');
        _profile = await ProfileService.getProfile(_session!.id);
        SensorService().startMonitoring();
        LocationService().startMonitoring(12.9716, 77.5946, radius: 500); 
      }
      SocketService().init(_session!.id);
    }
    return _session != null;
  }

  Future<bool> register(String name, String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    final (session, error) = await AuthService.register(name, email, password, role);
    _session = session;
    _lastError = error;
    
    _isLoading = false;
    notifyListeners();

    if (_session != null) {
      if (_session!.isPatient) {
        await ActivityService.updateActivity('Registered');
        _profile = await ProfileService.getProfile(_session!.id);
        SensorService().startMonitoring();
        LocationService().startMonitoring(12.9716, 77.5946, radius: 500); 
      }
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
    _profile = null;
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

