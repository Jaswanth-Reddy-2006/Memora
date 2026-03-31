import 'package:flutter/foundation.dart';
import 'api_client.dart';

class ActivityService {
  static Future<void> updateActivity(String action) async {
    try {
      await ApiClient.post('/activity/update', {'action': action});
    } catch (e) {
      debugPrint('Activity update error: $e');
    }
  }

  static Future<Map<String, dynamic>?> getActivityStatus(String userId) async {
    try {
      final res = await ApiClient.get('/activity/status/$userId');
      if (res.statusCode == 200) {
        return res.data;
      }


    } catch (e) {
       debugPrint('Get activity error: $e');
    }
    return null;
  }
}
