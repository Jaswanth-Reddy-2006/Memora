import 'package:flutter/foundation.dart';
import '../models/patient_profile.dart';
import 'api_client.dart';

class ProfileService {
  static Future<PatientProfileModel?> saveQuestionnaire(Map<String, dynamic> data) async {
    try {
      final res = await ApiClient.post('/profile/questionnaire', data);
      return PatientProfileModel.fromJson(res.data);
    } catch (e) {
      debugPrint('ProfileService.saveQuestionnaire error: $e');
      return null;
    }
  }

  static Future<PatientProfileModel?> getProfile(String patientId) async {
    try {
      final res = await ApiClient.get('/profile/$patientId');
      return PatientProfileModel.fromJson(res.data);
    } catch (e) {
      debugPrint('ProfileService.getProfile error: $e');
      return null;
    }
  }

  static Future<bool> saveMood(String patientId, Map<String, dynamic> data) async {
    try {
      await ApiClient.post('/profile/mood', {'patientId': patientId, ...data});
      return true;
    } catch (e) {
      debugPrint('ProfileService.saveMood error: $e');
      return false;
    }
  }
}
