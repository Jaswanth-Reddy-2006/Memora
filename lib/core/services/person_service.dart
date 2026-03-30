import '../models/person_profile.dart';
import 'api_client.dart';

class PersonService {
  static Future<List<PersonProfile>> getPersons(String patientId) async {
    try {
      final res = await ApiClient.get('/persons/$patientId');
      final list = res.data as List;
      return list.map((j) => PersonProfile.fromJson(j)).toList();
    } catch (e) {
      print('PersonService.getPersons error: $e');
      return [];
    }
  }

  static Future<PersonProfile?> addPerson(Map<String, dynamic> data) async {
    try {
      final res = await ApiClient.post('/persons', data);
      return PersonProfile.fromJson(res.data);
    } catch (e) {
      print('PersonService.addPerson error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> matchFace(String patientId, List<double> embedding) async {
    try {
      final res = await ApiClient.post('/persons/match', {
        'patientId': patientId,
        'embedding': embedding,
      });
      return res.data;
    } catch (e) {
      print('PersonService.matchFace error: $e');
      return null;
    }
  }

  static Future<bool> deletePerson(String personId) async {
    try {
      await ApiClient.dio.delete('/persons/$personId');
      return true;
    } catch (e) {
      print('PersonService.deletePerson error: $e');
      return false;
    }
  }
}
