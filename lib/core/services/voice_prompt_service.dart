import 'package:flutter_tts/flutter_tts.dart';

class VoicePromptService {
  static final VoicePromptService _instance = VoicePromptService._internal();
  factory VoicePromptService() => _instance;
  VoicePromptService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.4); // Slower for elderly users
    _isInitialized = true;
  }

  Future<void> speak(String text) async {
    await init();
    print('🗣️ Speaking: $text');
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
