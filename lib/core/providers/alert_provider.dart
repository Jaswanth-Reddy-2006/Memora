import 'dart:async';
import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../services/alert_service.dart';
import '../services/socket_service.dart';

class AlertProvider extends ChangeNotifier {
  List<AlertModel> _alerts = [];
  bool _isLoading = false;

  AlertProvider() {
    fetchAlerts();
    _setupSocketListener();
  }

  void _setupSocketListener() {
    SocketService().on('new_alert', (data) {
      final newAlert = AlertService.fromJson(data);
      _alerts.insert(0, newAlert);
      notifyListeners();
    });
  }

  List<AlertModel> get allAlerts => List.unmodifiable(_alerts);

  List<AlertModel> get activeAlerts =>
      _alerts.where((a) => !a.isDismissed).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  int get activeCount => activeAlerts.length;

  bool get hasHighSeverity =>
      activeAlerts.any((a) => a.severity == AlertSeverity.high);

  Future<void> fetchAlerts() async {
    _isLoading = true;
    notifyListeners();

    _alerts = await AlertService.getAlerts();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEmergencyAlert() async {
    final success = await AlertService.createAlert(
      title: 'SOS Triggered',
      description: 'Patient pressed the emergency button or used a voice command.',
      type: 'emergency',
      severity: 'high',
    );
    if (success) fetchAlerts();
  }

  Future<void> dismissAlert(String id) async {
    final success = await AlertService.dismissAlert(id);
    if (success) {
      final idx = _alerts.indexWhere((a) => a.id == id);
      if (idx != -1) {
        _alerts[idx].isDismissed = true;
        notifyListeners();
      }
    }
  }

  Future<void> dismissAll() async {
    for (final a in activeAlerts) {
      await AlertService.dismissAlert(a.id);
      a.isDismissed = true;
    }
    notifyListeners();
  }
}
