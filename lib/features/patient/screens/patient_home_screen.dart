import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/providers/alert_provider.dart';
import '../../../core/utils/voice_command_parser.dart';
import '../../../core/services/sensor_service.dart';
import '../../../core/services/location_service.dart';
import '../../auth/screens/login_screen.dart';
import '../../../core/services/voice_prompt_service.dart';


class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> with SingleTickerProviderStateMixin {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = '';
  
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    
    _pulseCtrl = AnimationController(
       vsync: this,
       duration: const Duration(milliseconds: 900),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    // Proactive Welcome
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = context.read<SessionProvider>().session;
      VoicePromptService().speak("Hello ${session?.name ?? 'there'}. I am monitoring your safety. Tap the microphone if you need help.");
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ... (rest of the methods remain similar, but let's focus on build)

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>().session;
    final sensorService = context.watch<SensorService>();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 120), // Height for bottom nav space
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: Row(
                        children: [
                          Expanded(
                             child: GestureDetector(
                                onLongPress: () => _showSimMenu(context),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                       'Hi, ${session?.name ?? 'User'} 👋',
                                       style: GoogleFonts.poppins(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                       ),
                                       overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                       'How are you feeling today?',
                                       style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                       ),
                                    ),
                                  ],
                                ),
                             ),
                          ),
                          _SmallActionBtn(
                             icon: Icons.logout_rounded, 
                             onTap: () {
                                context.read<SessionProvider>().logout();
                                Navigator.of(context).pushReplacementNamed('/role-selection');
                             }
                          ),
                        ],
                      ),
                    ),
    
                    // Safety Insight Card (NEW)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _PulsatingIndicator(color: AppColors.success),
                                const SizedBox(width: 12),
                                Text(
                                  'AI SAFETY ACTIVE',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.success,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _InsightStat(label: 'Uptime', value: 'Active Now', icon: Icons.timer_outlined),
                                Container(width: 1, height: 30, color: Colors.grey[200]),
                                _InsightStat(label: 'Sync', value: 'Real-time', icon: Icons.sync_rounded),
                                Container(width: 1, height: 30, color: Colors.grey[200]),
                                _InsightStat(label: 'Protection', value: 'Multi-layer', icon: Icons.security_rounded),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
    
                    const SizedBox(height: 40),
                    
                    // Voice Output / Prompt
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _isListening ? _text : (_text.isNotEmpty ? '"$_text"' : 'Tap to speak with me'),
                        textAlign: TextAlign.center,
                         style: GoogleFonts.poppins(
                           fontSize: 26,
                           fontWeight: FontWeight.w700,
                           color: _isListening ? AppColors.primary : AppColors.textPrimary,
                         ),
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Giant Voice Button
                    GestureDetector(
                      onTap: _listen,
                      child: AnimatedBuilder(
                         animation: _pulseAnim,
                         builder: (context, child) => Transform.scale(
                            scale: _pulseAnim.value,
                            child: child,
                         ),
                         child: Container(
                           width: 220,
                           height: 220,
                           decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                 colors: _isListening 
                                   ? [AppColors.success, AppColors.successDark]
                                   : [AppColors.primary, AppColors.primaryDark],
                                 begin: Alignment.topLeft,
                                 end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                 BoxShadow(
                                    color: (_isListening ? AppColors.success : AppColors.primary).withOpacity(0.4),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                    offset: const Offset(0, 10),
                                 )
                              ]
                           ),
                           child: Icon(
                              _isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                              color: Colors.white,
                              size: 100,
                           ),
                         ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    
            // Navigation Bar (Fixed at bottom)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                 padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                 decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
                    boxShadow: [
                       BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 25,
                          offset: const Offset(0, -5),
                       )
                    ]
                 ),
                 child: SafeArea(
                   top: false,
                   child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                         _BottomNavBtn(icon: Icons.medication_rounded, label: 'Meds', onTap: () => Navigator.of(context).pushNamed('/reminder')),
                         _BottomNavBtn(icon: Icons.checklist_rounded, label: 'Schedule', onTap: () => Navigator.of(context).pushNamed('/task-guidance')),
                         _BottomNavBtn(icon: Icons.face_retouching_natural_rounded, label: 'Who?', color: AppColors.info, onTap: () => Navigator.of(context).pushNamed('/scan-person')),
                         _BottomNavBtn(
                            icon: Icons.emergency_rounded, 
                            label: 'SOS', 
                            color: AppColors.emergency,
                            onTap: () => Navigator.of(context).pushNamed('/emergency'),
                         ),
                      ],
                   ),
                 ),
              ),
            ),


            // FALL CONFIRMATION OVERLAY
            if (sensorService.isFallPending)
              Container(
                color: Colors.black.withOpacity(0.85),
                width: double.infinity,
                height: double.infinity,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.emergency, size: 100),
                        const SizedBox(height: 20),
                        Text(
                          'FALL DETECTED!',
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'Are you okay? We will notify your family in 15 seconds.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 40),
                        GestureDetector(
                          onTap: () => sensorService.cancelFall(),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 30),
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.success.withOpacity(0.5),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                )
                              ]
                            ),
                            child: Center(
                              child: Text(
                                "I AM OKAY ✅",
                                style: GoogleFonts.poppins(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Tap the button if you don\'t need help',
                          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) => print('onStatus: $val'),
        onError: (val) => print('onError: $val'),
      );
      if (available) {
        setState(() => _isListening = true);
        _pulseCtrl.repeat(reverse: true);
        _speech.listen(
          onResult: (val) => setState(() {
            _text = val.recognizedWords;
            if (val.finalResult) {
              _isListening = false;
              _pulseCtrl.stop();
              _handleVoiceCommand(_text);
            }
          }),
        );
      }
    } else {
      setState(() => _isListening = false);
      _pulseCtrl.stop();
      _speech.stop();
    }
  }

  void _handleVoiceCommand(String text) {
    final route = VoiceCommandParser.parseCommand(text);
    if (route.isNotEmpty) {
      if (route == '/emergency') {
        context.read<AlertProvider>().addEmergencyAlert();
      }
      Navigator.of(context).pushNamed(route);
    }
  }

  void _showSimMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '🛠️ Simulation & Debug',
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Trigger safety events to verify system response.',
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            _SimButton(
              title: 'Trigger Mock Fall (35g)',
              icon: Icons.warning_rounded,
              color: AppColors.emergency,
              onTap: () {
                Navigator.pop(context);
                context.read<SensorService>().simulateFall(force: 35.0);
              },
            ),
            const SizedBox(height: 12),
            _SimButton(
              title: 'Simulate Safe Zone Exit (800m)',
              icon: Icons.location_off_rounded,
              color: AppColors.primary,
              onTap: () {
                Navigator.pop(context);
                context.read<LocationService>().simulateMovement(14.0, 78.0); // Out of zone
              },
            ),
            const SizedBox(height: 12),
            _SimButton(
              title: 'Simulate Normal Movement (Home)',
              icon: Icons.home_rounded,
              color: AppColors.success,
              onTap: () {
                Navigator.pop(context);
                context.read<LocationService>().simulateMovement(12.9716, 77.5946); // Close to home
              },
            ),
            const SizedBox(height: 12),
            _SimButton(
              title: 'Mock Voice Prompt',
              icon: Icons.record_voice_over_rounded,
              color: AppColors.accent,
              onTap: () {
                Navigator.pop(context);
                VoicePromptService().speak("This is a simulation of the voice assistant guidance.");
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SmallActionBtn extends StatelessWidget {


  final IconData icon;
  final VoidCallback onTap;

  const _SmallActionBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 24),
      ),
    );
  }
}

class _InsightStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InsightStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary.withOpacity(0.6), size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}


class _SimButton extends StatelessWidget {

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SimButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}


class _BottomNavBtn extends StatelessWidget {
   final IconData icon;
   final String label;
   final Color color;
   final VoidCallback onTap;
   
   const _BottomNavBtn({required this.icon, required this.label, this.color = AppColors.primary, required this.onTap});
   
   @override
   Widget build(BuildContext context) {
      return GestureDetector(
         onTap: onTap,
         child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                     color: color.withOpacity(0.1),
                     shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 28),
               ),
               const SizedBox(height: 6),
               Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            ],
         ),
      );
   }
}

class _PulsatingIndicator extends StatefulWidget {
  final Color color;
  const _PulsatingIndicator({required this.color});

  @override
  State<_PulsatingIndicator> createState() => _PulsatingIndicatorState();
}

class _PulsatingIndicatorState extends State<_PulsatingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
  }
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(begin: 0.8, end: 1.2).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut)),
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}

