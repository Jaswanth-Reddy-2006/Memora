import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/services/person_service.dart';
import '../../../core/services/voice_prompt_service.dart';

class ScanPersonScreen extends StatefulWidget {
  const ScanPersonScreen({super.key});

  @override
  State<ScanPersonScreen> createState() => _ScanPersonScreenState();
}

class _ScanPersonScreenState extends State<ScanPersonScreen> with SingleTickerProviderStateMixin {
  bool _isScanning = false;
  bool _hasResult = false;
  Map<String, dynamic>? _matchResult;
  late AnimationController _scanAnimCtrl;

  @override
  void initState() {
    super.initState();
    _scanAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _scanAnimCtrl.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
    final session = context.read<SessionProvider>().session;
    if (session == null) return;

    setState(() {
      _isScanning = true;
      _hasResult = false;
      _matchResult = null;
    });
    _scanAnimCtrl.repeat();

    // Simulate scanning delay (2-3 seconds)
    await Future.delayed(const Duration(seconds: 3));

    // Generate a mock embedding and try to match
    final mockEmbedding = List.generate(128, (_) => Random().nextDouble());
    final result = await PersonService.matchFace(session.id, mockEmbedding);

    _scanAnimCtrl.stop();

    if (mounted) {
      setState(() {
        _isScanning = false;
        _hasResult = true;
        _matchResult = result;
      });

      // Voice feedback
      if (result != null && result['matched'] == true) {
        final name = result['person']?['name'] ?? 'someone';
        final rel = result['person']?['relationship'] ?? '';
        final isWarning = result['person']?['isWarning'] == true;

        if (isWarning) {
          VoicePromptService().speak('Please be careful, ${session.name}. This person is not in your safe circle. I have notified your caregiver.');
        } else {
          VoicePromptService().speak('This is $name, your $rel. They are here to help.');
        }
      } else {
        VoicePromptService().speak('I don\'t recognize this person. You can ask your caregiver to add them.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0F1A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Who\'s This?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Camera placeholder / scan area
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D2E),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: _isScanning 
                    ? AppColors.primary.withValues(alpha: 0.6) 
                    : Colors.white.withValues(alpha: 0.1),
                  width: 2,
                ),
              ),
              child: Stack(
                children: [
                  // Grid overlay
                  Center(
                    child: _isScanning
                      ? _buildScanAnimation()
                      : _hasResult
                        ? _buildResultDisplay()
                        : _buildIdleState(),
                  ),

                  // Corner markers
                  ..._buildCornerMarkers(),
                ],
              ),
            ),
          ),

          // Action area
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  if (_hasResult && _matchResult != null)
                    _buildResultCard()
                  else
                    const Spacer(),

                  // Scan button
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: GestureDetector(
                      onTap: _isScanning ? null : _startScan,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _isScanning
                              ? [Colors.grey, Colors.grey.shade600]
                              : [AppColors.primary, AppColors.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isScanning ? Icons.hourglass_top_rounded : Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdleState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.face_retouching_natural_rounded, size: 64, color: Colors.white.withValues(alpha: 0.15)),
        const SizedBox(height: 16),
        Text(
          'Point camera at a person',
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white.withValues(alpha: 0.4)),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap the button below to scan',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withValues(alpha: 0.25)),
        ),
      ],
    );
  }

  Widget _buildScanAnimation() {
    return AnimatedBuilder(
      animation: _scanAnimCtrl,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: 1.0 + 0.1 * sin(_scanAnimCtrl.value * 2 * pi),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.6), width: 3),
                ),
                child: const Icon(Icons.face_rounded, color: AppColors.primary, size: 60),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Scanning...',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildResultDisplay() {
    final matched = _matchResult?['matched'] == true;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (matched ? AppColors.success : AppColors.emergency).withValues(alpha: 0.15),
            border: Border.all(
              color: matched ? AppColors.success : AppColors.emergency,
              width: 3,
            ),
          ),
          child: Icon(
            matched ? Icons.check_circle_rounded : Icons.help_outline_rounded,
            color: matched ? AppColors.success : AppColors.emergency,
            size: 50,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          matched ? 'Person Recognized!' : 'Unknown Person',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: matched ? AppColors.success : AppColors.emergency,
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    final matched = _matchResult?['matched'] == true;
    final person = _matchResult?['person'];

    return Expanded(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1D2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (matched ? AppColors.success : Colors.white).withValues(alpha: 0.2),
          ),
        ),
        child: matched && person != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                    const SizedBox(width: 8),
                    Text('Identified', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.success)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  person['name'] ?? 'Unknown',
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Your ${person['relationship'] ?? ''}',
                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryLight),
                  ),
                ),
                if (person['notes'] != null && person['notes'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    person['notes'],
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Seen ${person['interactionCount'] ?? 0} times',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.white38, fontStyle: FontStyle.italic),
                ),
              ],
            )
          : Center(
              child: Text(
                'This person is not in your memory.\nAsk your caregiver to add them.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white54),
              ),
            ),
      ),
    );
  }

  List<Widget> _buildCornerMarkers() {
    const size = 20.0;
    const color = AppColors.primary;
    return [
      Positioned(top: 16, left: 16, child: _corner(color, size, true, true)),
      Positioned(top: 16, right: 16, child: _corner(color, size, true, false)),
      Positioned(bottom: 16, left: 16, child: _corner(color, size, false, true)),
      Positioned(bottom: 16, right: 16, child: _corner(color, size, false, false)),
    ];
  }

  Widget _corner(Color color, double size, bool top, bool left) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(color: color, top: top, left: left),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final bool top;
  final bool left;
  _CornerPainter({required this.color, required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    if (top && left) {
      path.moveTo(0, size.height);
      path.lineTo(0, 0);
      path.lineTo(size.width, 0);
    } else if (top && !left) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (!top && left) {
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
