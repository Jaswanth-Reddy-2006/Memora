import 'package:flutter/foundation.dart';
import 'api_client.dart';

class PairingService {
  static Future<Map<String, dynamic>?> generateCode() async {
    try {
      final res = await ApiClient.post('/pairing/generate', {});
      return res.data;
    } catch (e) {
      debugPrint('PairingService.generateCode error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> redeemCode(String code) async {
    try {
      final res = await ApiClient.post('/pairing/redeem', {'code': code});
      return res.data;
    } catch (e) {
      debugPrint('PairingService.redeemCode error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getLinkStatus() async {
    try {
      final res = await ApiClient.get('/pairing/status');
      return res.data;
    } catch (e) {
      debugPrint('PairingService.getLinkStatus error: $e');
      return null;
    }
  }
}
