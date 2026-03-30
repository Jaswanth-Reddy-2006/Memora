import '../models/patient_profile.dart';
import 'api_client.dart';

class ProfileService {
  static Future<PatientProfileModel?> saveQuestionnaire(Map<String, dynamic> data) async {
    try {
      final res = await ApiClient.post('/profile/questionnaire', data);
      return PatientProfileModel.fromJson(res.data);
    } catch (e) {
      print('ProfileService.saveQuestionnaire error: $e');
      return null;
    }
  }

  static Future<PatientProfileModel?> getProfile(String patientId) async {
    try {
      final res = await ApiClient.get('/profile/$patientId');
      return PatientProfileModel.fromJson(res.data);
    } catch (e) {
      print('ProfileService.getProfile error: $e');
      return null;
    }
  }
}
