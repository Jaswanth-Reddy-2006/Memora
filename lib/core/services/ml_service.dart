import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';

class MLService extends ChangeNotifier {
  static final MLService _instance = MLService._internal();
  factory MLService() => _instance;
  MLService._internal();

  final FaceDetector _faceDetector = GoogleMlKit.vision.faceDetector();
  final ImageLabeler _imageLabeler = GoogleMlKit.vision.imageLabeler();

  bool _isProcessing = false;

  Future<List<Face>> detectFaces(InputImage inputImage) async {
    if (_isProcessing) return [];
    _isMonitoring();
    
    try {
      final faces = await _faceDetector.processImage(inputImage);
      return faces;
    } catch (e) {
      print('Face detection error: $e');
    } finally {
      _stopMonitoring();
    }
    return [];
  }

  Future<List<ImageLabel>> detectObjects(InputImage inputImage) async {
    if (_isProcessing) return [];
    _isMonitoring();
    
    try {
      final labels = await _imageLabeler.processImage(inputImage);
      return labels;
    } catch (e) {
      print('Object detection error: $e');
    } finally {
      _stopMonitoring();
    }
    return [];
  }

  void _isMonitoring() => _isProcessing = true;
  void _stopMonitoring() => _isProcessing = false;

  void dispose() {
    _faceDetector.close();
    _imageLabeler.close();
    super.dispose();
  }
}
