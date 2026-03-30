import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:camera/camera.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/ml_service.dart';

class FaceRecognitionScreen extends StatefulWidget {
  const FaceRecognitionScreen({super.key});

  @override
  State<FaceRecognitionScreen> createState() => _FaceRecognitionScreenState();
}

class _FaceRecognitionScreenState extends State<FaceRecognitionScreen> {
  CameraController? _controller;
  bool _isBusy = false;
  List<Face> _faces = [];
  bool _identified = false;
  String _personName = "Unknown";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _controller = CameraController(
      cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      ),
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _controller?.initialize();
    if (mounted) {
      _controller?.startImageStream(_processCameraImage);
      setState(() {});
    }
  }

  void _processCameraImage(CameraImage image) async {
    if (_isBusy) return;
    _isBusy = true;

    final inputImage = _inputImageFromCameraImage(image);
    if (inputImage == null) {
      _isBusy = false;
      return;
    }

    final faces = await MLService().detectFaces(inputImage);
    
    if (mounted) {
      setState(() {
        _faces = faces;
        if (faces.isNotEmpty && !_identified) {
          // Mock identification logic for demo
          _identified = true;
          _personName = "Your son, Rahul";
        }
      });
    }
    
    _isBusy = false;
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    // Helper to convert camera image to ML Kit InputImage
    // Simplified for MVP example
    return null; // In real implementation, use image rotation and format utils
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0F1A),
        foregroundColor: Colors.white,
        title: Text('AI Vision', style: GoogleFonts.poppins()),
      ),
      body: Stack(
        children: [
          // Live Camera Feed
          Positioned.fill(
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: CameraPreview(_controller!),
            ),
          ),
          
          // AI Overlay
          Positioned.fill(
            child: CustomPaint(
              painter: _FacePainter(faces: _faces),
            ),
          ),

          // Identification Result
          if (_identified)
            Positioned(
              bottom: 40,
              left: 24,
              right: 24,
              child: _ResultCard(name: _personName),
            ),
        ],
      ),
    );
  }
}

class _FacePainter extends CustomPainter {
  final List<Face> faces;
  _FacePainter({required this.faces});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = AppColors.primary;

    for (var face in faces) {
      canvas.drawRect(face.boundingBox, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _ResultCard extends StatelessWidget {
  final String name;
  const _ResultCard({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D2E).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Person Identified', style: GoogleFonts.poppins(color: AppColors.success, fontSize: 12)),
              Text(name, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

