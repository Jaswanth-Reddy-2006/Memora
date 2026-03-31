import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/foundation.dart';
import 'alert_service.dart';
import 'voice_prompt_service.dart';

class SensorService extends ChangeNotifier {
  static final SensorService _instance = SensorService._internal();
  factory SensorService() => _instance;
  SensorService._internal();

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  bool _isMonitoring = false;
  bool _isFallPending = false;
  Timer? _fallTimer;
  
  // Fall detection thresholds
  static const double _fallThreshold = 25.0; // m/s^2 (Sudden impact)
  
  bool get isMonitoring => _isMonitoring;
  bool get isFallPending => _isFallPending;

  void startMonitoring() {
    if (_isMonitoring) return;
    _isMonitoring = true;

    try {
      _accelerometerSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
        if (_isFallPending) return;

        double acceleration = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        
        if (acceleration > _fallThreshold) {
          _initiateFallConfirmation(acceleration);
        }
      }, onError: (e) {
        debugPrint('⚠️ Sensor Hardware Unavailable: $e');
        _isMonitoring = false;
      });
      debugPrint('🟢 Sensor monitoring (Native) started...');
    } catch (e) {
      debugPrint('⚠️ Sensor Hardware initialization failed: $e');
      _isMonitoring = false;
    }
    notifyListeners();
  }


  void _initiateFallConfirmation(double force) {
    _isFallPending = true;
    notifyListeners();
    
    // Proactive Voice Prompt
    VoicePromptService().speak("I detected a potential fall. Are you okay? Please press the I am Okay button within 15 seconds if you do not need help.");

    _fallTimer = Timer(const Duration(seconds: 15), () {
      if (_isFallPending) {
        _sendFallAlert(force);
      }
    });
  }

  Future<void> _sendFallAlert(double force) async {
    _isFallPending = false;
    notifyListeners();

    await AlertService.createAlert(
      title: 'Fall Detected!',
      description: 'The device detected a sudden impact of ${force.toStringAsFixed(1)} m/s². Urgent check required (No response from patient).',
      type: 'fall_detected',
      severity: 'high'
    );
    
    VoicePromptService().speak("Sending emergency alert to your caregiver now.");
  }

  void cancelFall() {
    _fallTimer?.cancel();
    _isFallPending = false;
    VoicePromptService().speak("Glad to hear you are okay. Alert cancelled.");
    notifyListeners();
  }

  void stopMonitoring() {
    _accelerometerSubscription?.cancel();
    _fallTimer?.cancel();
    _isMonitoring = false;
    _isFallPending = false;
    notifyListeners();
  }

  // ████████████████████████████████████████████████████████████████████████████
  // Simulation Methods (Testing Only)
  // ████████████████████████████████████████████████████████████████████████████

  void simulateFall({double force = 30.0}) {
    if (_isFallPending) return;
    debugPrint('🧪 Simulation: Triggering mock fall with force $force m/s²');
    _initiateFallConfirmation(force);
  }
}


