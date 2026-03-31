import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/alert_provider.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  // Flow states: idle → countdown → calling
  String _phase = 'idle'; // 'idle' | 'countdown' | 'calling'
  int _countdown = 5;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.14).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _phase = 'countdown';
      _countdown = 5;
    });
    _pulseCtrl.stop();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_countdown <= 1) {
        t.cancel();
        _triggerCall();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    setState(() => _phase = 'idle');
    _pulseCtrl.repeat(reverse: true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Emergency cancelled',
            style: GoogleFonts.poppins(fontSize: 14)),
        backgroundColor: AppColors.textSecondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _triggerCall() {
    setState(() => _phase = 'calling');
    // Log emergency alert
    context.read<AlertProvider>().addEmergencyAlert();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFB71C1C),
              Color(0xFFE53935),
              Color(0xFFEF5350),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: _phase == 'idle'
                        ? () => Navigator.of(context).pop()
                        : null,
                    child: AnimatedOpacity(
                      opacity: _phase == 'idle' ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ),
                const Spacer(),

                // Warning icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: Colors.white, size: 44),
                ),
                const SizedBox(height: 20),
                Text(
                  'EMERGENCY',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _phase == 'idle'
                      ? 'Press the button below to\nalert your caregiver immediately'
                      : _phase == 'countdown'
                          ? 'Sending alert in $_countdown seconds...\nTap to cancel'
                          : 'Caregiver has been notified',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 48),

                // ── SOS / Countdown button ─────────────────
                GestureDetector(
                  onTap: _phase == 'idle'
                      ? _startCountdown
                      : _phase == 'countdown'
                          ? _cancelCountdown
                          : null,
                  child: AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (ctx, child) {
                      final scale =
                          _phase == 'idle' ? _pulseAnim.value : 1.0;
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 40,
                            spreadRadius: 8,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_phase == 'idle') ...[
                            const Icon(Icons.sos_rounded,
                                size: 64, color: AppColors.emergency),
                            const SizedBox(height: 8),
                            Text(
                              'S·O·S',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.emergency,
                                letterSpacing: 4,
                              ),
                            ),
                          ] else if (_phase == 'countdown') ...[
                            Text(
                              '$_countdown',
                              style: GoogleFonts.poppins(
                                fontSize: 64,
                                fontWeight: FontWeight.w900,
                                color: AppColors.emergency,
                              ),
                            ),
                            Text(
                              'TAP TO CANCEL',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                                letterSpacing: 1,
                              ),
                            ),
                          ] else ...[
                            const Icon(Icons.phone_in_talk_rounded,
                                size: 64, color: AppColors.emergency),
                            const SizedBox(height: 8),
                            Text(
                              'CALLING',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.emergency,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Status
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: _phase == 'calling'
                      ? Column(
                          key: const ValueKey('calling'),
                          children: [
                            const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 3),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Calling caregiver...',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '🚨 Alert logged • Location shared',
                              style: GoogleFonts.poppins(
                                  fontSize: 14, color: Colors.white70),
                            ),
                          ],
                        )
                      : Text(
                          _phase == 'idle'
                              ? 'Tap SOS to call for help'
                              : 'Tap the button to cancel',
                          key: const ValueKey('idle'),
                          style: GoogleFonts.poppins(
                              fontSize: 16, color: Colors.white70),
                        ),
                ),

                const Spacer(),

                // Emergency contacts row
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _EmergencyContact(
                          name: 'Rahul', relation: 'Son', icon: Icons.person),
                      _EmergencyContact(
                          name: 'Priya',
                          relation: 'Daughter',
                          icon: Icons.person),
                      _EmergencyContact(
                          name: '112',
                          relation: 'Ambulance',
                          icon: Icons.local_hospital_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmergencyContact extends StatelessWidget {
  final String name;
  final String relation;
  final IconData icon;
  const _EmergencyContact(
      {required this.name, required this.relation, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
        const SizedBox(height: 6),
        Text(name,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
        Text(relation,
            style:
                GoogleFonts.poppins(fontSize: 11, color: Colors.white70)),
      ],
    );
  }
}
