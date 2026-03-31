import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

import 'package:flutter/foundation.dart';

class MLService extends ChangeNotifier {
  static final MLService _instance = MLService._internal();
  factory MLService() => _instance;
  MLService._internal();

  final FaceDetector _faceDetector = FaceDetector(options: FaceDetectorOptions());
  final ImageLabeler _imageLabeler = ImageLabeler(options: ImageLabelerOptions());


  bool _isProcessing = false;

  Future<List<Face>> detectFaces(InputImage inputImage) async {
    if (_isProcessing) return [];
    _isMonitoring();
    
    try {
      final faces = await _faceDetector.processImage(inputImage);
      return faces;
    } catch (e) {
      debugPrint('Face detection error: $e');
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
      debugPrint('Object detection error: $e');
    } finally {
      _stopMonitoring();
    }
    return [];
  }

  void _isMonitoring() => _isProcessing = true;
  void _stopMonitoring() => _isProcessing = false;

  @override
  void dispose() {
    _faceDetector.close();
    _imageLabeler.close();
    super.dispose();
  }
}
