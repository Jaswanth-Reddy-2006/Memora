import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Shows a "Listening…" bottom sheet that simulates a voice command.
/// After recognition it navigates to the given route.
Future<void> showVoiceModal(
  BuildContext context, {
  String simulatedCommand = 'Take medicine',
  String navigateTo = '/reminder',
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    builder: (_) => _VoiceModalContent(
      simulatedCommand: simulatedCommand,
      navigateTo: navigateTo,
    ),
  );
}

class _VoiceModalContent extends StatefulWidget {
  final String simulatedCommand;
  final String navigateTo;
  const _VoiceModalContent({
    required this.simulatedCommand,
    required this.navigateTo,
  });

  @override
  State<_VoiceModalContent> createState() => _VoiceModalContentState();
}

class _VoiceModalContentState extends State<_VoiceModalContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  String _statusText = 'Listening...';
  bool _recognized = false;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    // Simulate recognition after 1.5s
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _statusText = '"${widget.simulatedCommand}"';
        _recognized = true;
      });
      _pulseCtrl.stop();

      // Then navigate after another 1s
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        Navigator.of(context).pop(); // close modal
        Navigator.of(context).pushNamed(widget.navigateTo);
      });
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 28),

          // Mic animation
          ScaleTransition(
            scale: _recognized
                ? const AlwaysStoppedAnimation(1.0)
                : _pulseAnim,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _recognized
                      ? [AppColors.success, AppColors.successDark]
                      : [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_recognized ? AppColors.success : AppColors.primary)
                        .withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                _recognized ? Icons.check_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Status text
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _statusText,
              key: ValueKey(_statusText),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: _recognized ? 22 : 18,
                fontWeight:
                    _recognized ? FontWeight.w700 : FontWeight.w500,
                color: _recognized
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ),

          const SizedBox(height: 8),
          Text(
            _recognized
                ? 'Got it! Navigating now…'
                : 'Speak a command clearly',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
