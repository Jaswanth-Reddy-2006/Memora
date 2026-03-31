import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import 'alert_service.dart';

class LocationService extends ChangeNotifier {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  StreamSubscription<Position>? _positionSubscription;
  bool _isMonitoring = false;
  
  // Safe Zone (Default to a 500m radius)
  double? _targetLat;
  double? _targetLng;
  double _safeRadius = 500.0;

  void startMonitoring(double lat, double lng, {double radius = 500.0}) {
    if (_isMonitoring) return;
    _isMonitoring = true;
    _targetLat = lat;
    _targetLng = lng;
    _safeRadius = radius;

    try {
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((Position position) {
        double distance = Geolocator.distanceBetween(
          _targetLat!, _targetLng!, 
          position.latitude, position.longitude
        );

        if (distance > _safeRadius) {
          _handleGeofenceBreach(distance);
        }
      }, onError: (e) {
        debugPrint('⚠️ GPS Hardware Unavailable: $e');
        _isMonitoring = false;
      });
      debugPrint('🟢 Location monitoring (Native) started...');
    } catch (e) {
      debugPrint('⚠️ GPS Initialization failed: $e');
      _isMonitoring = false;
    }
    notifyListeners();
  }


  Future<void> _handleGeofenceBreach(double distance) async {
    // Notify Server
    await AlertService.createAlert(
      title: 'Geofence Breach!',
      description: 'The patient has moved ${distance.toInt()} meters away from the safe zone.',
      type: 'geofence_breach',
      severity: 'high'
    );
  }

  void stopMonitoring() {
    _positionSubscription?.cancel();
    _isMonitoring = false;
    notifyListeners();
  }

  // ████████████████████████████████████████████████████████████████████████████
  // Simulation Methods (Testing Only)
  // ██████████████████████████████████████████████████████████u██████████████████

  void simulateMovement(double lat, double lng) {
    if (_targetLat == null || _targetLng == null) return;
    
    double distance = Geolocator.distanceBetween(
      _targetLat!, _targetLng!, 
      lat, lng
    );

    debugPrint('🧪 Simulation: Mock movement to ($lat, $lng). Distance: ${distance.toStringAsFixed(1)}m');

    if (distance > _safeRadius) {
      debugPrint('🚨 GEOFENCE BREACH (Simulated)!');
      _handleGeofenceBreach(distance);
    }
    notifyListeners();
  }
}

