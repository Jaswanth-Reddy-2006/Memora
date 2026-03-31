import 'package:flutter/foundation.dart';
import 'api_client.dart';
import '../models/alert_model.dart';

class AlertService {
  static Future<List<AlertModel>> getAlerts() async {
    try {
      final res = await ApiClient.get('/alerts');
      if (res.statusCode == 200) {
        final List data = res.data;
        return data.map((a) => fromJson(a)).toList();
      }

    } catch (e) {
      debugPrint('Get alerts error: $e');
    }
    return [];
  }

  static Future<bool> createAlert({
    required String title,
    required String description,
    required String type,
    required String severity,
  }) async {
    try {
      final res = await ApiClient.post('/alerts', {
        'title': title,
        'description': description,
        'type': type,
        'severity': severity,
      });
      return res.statusCode == 201;
    } catch (e) {
      debugPrint('Create alert error: $e');
    }
    return false;
  }

  static Future<bool> dismissAlert(String id) async {
    try {
      final res = await ApiClient.patch('/alerts/$id/dismiss', {});
      return res.statusCode == 200;
    } catch (e) {
       debugPrint('Dismiss alert error: $e');
    }
    return false;
  }

  static AlertType _parseType(String t) {
    switch (t) {
      case 'missed_medicine': return AlertType.missedMedicine;
      case 'missed_task': return AlertType.general;
      case 'inactivity': return AlertType.inactivity;
      case 'emergency': return AlertType.emergency;
      default: return AlertType.general;
    }
  }

  static AlertSeverity _parseSeverity(String s) {
    switch (s) {
      case 'high': return AlertSeverity.high;
      case 'medium': return AlertSeverity.medium;
      case 'low': return AlertSeverity.low;
      default: return AlertSeverity.medium;
    }
  }

  static AlertModel fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: json['_id'],
      title: json['title'],
      description: json['description'],
      type: _parseType(json['type']),
      severity: _parseSeverity(json['severity']),
      timestamp: DateTime.parse(json['timestamp']).toLocal(),
      isDismissed: json['status'] == 'dismissed',
    );
  }
}

