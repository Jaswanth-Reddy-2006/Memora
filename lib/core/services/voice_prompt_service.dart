import 'package:flutter/foundation.dart';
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
    _isInitialized = true;
  }

  Future<void> speak(String text, {String style = 'comforting'}) async {
    await init();
    
    // Adjust TTS parameters based on style
    switch (style) {
      case 'cheerful':
        await _tts.setPitch(1.2);
        await _tts.setSpeechRate(0.45);
        break;
      case 'professional':
        await _tts.setPitch(0.9);
        await _tts.setSpeechRate(0.5);
        break;
      case 'comforting':
      default:
        await _tts.setPitch(1.0);
        await _tts.setSpeechRate(0.35); // Softer and slower
        break;
    }

    debugPrint('🗣️ Speaking ($style): $text');
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
