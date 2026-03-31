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
import '../../../core/services/voice_prompt_service.dart';
import '../../../core/services/profile_service.dart';
import '../widgets/memory_anchor_widget.dart';
import 'memory_game_screen.dart';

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

  bool get _isBedtime => DateTime.now().hour >= 20 || DateTime.now().hour < 5;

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
      final sessionProvider = context.read<SessionProvider>();
      final session = sessionProvider.session;
      final style = sessionProvider.profile?.assistantStyle ?? 'comforting';
      VoicePromptService().speak(
        "Hello ${session?.name ?? 'there'}. It's a beautiful day. Would you like to look at some photos together?", 
        style: style
      );
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionProvider = context.watch<SessionProvider>();
    final session = sessionProvider.session;
    final sensorService = context.watch<SensorService>();
    
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 120),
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
                                  Navigator.of(context).pushNamedAndRemoveUntil('/role-selection', (route) => false);
                               }
                            ),
                          ],
                        ),
                      ),
                      
                      // ── NOSTALGIA LOOP (PHASE 6) ─────────────
                      const MemoryAnchorWidget(),

                      // ── DAY IN REVIEW (PHASE 6) ──────────────
                      if (_isBedtime)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.success, AppColors.successDark],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(color: AppColors.success.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))
                              ],
                            ),
                            child: Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Row(children: [const Icon(Icons.stars_rounded, color: Colors.white, size: 28), const SizedBox(width: 12), Text('Great Day!', style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800))]),
                                 const SizedBox(height: 12),
                                 Text('You walked 1,200 steps and took all your medications. You are doing amazing!', style: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.9), fontSize: 15, height: 1.4)),
                               ],
                            ),
                          ),
                        ),
                    
                      // Pairing Prompt
                      if (session != null && !sessionProvider.isLinked)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.primaryDark],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.link_rounded, color: Colors.white, size: 24),
                                    const SizedBox(width: 12),
                                    Text('LINK CAREGIVER', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white.withValues(alpha: 0.9), letterSpacing: 1.2)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text('Pair with your caregiver to enable real-time safety alerts and help recognition.', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white.withValues(alpha: 0.8), height: 1.4)),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => Navigator.of(context).pushNamed('/pairing'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.primary,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    child: Text('Pair Now', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // AI Safety Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 10))],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const _PulsatingIndicator(color: AppColors.success),
                                  const SizedBox(width: 12),
                                  Text('AI SAFETY ACTIVE', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.success, letterSpacing: 1.0)),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  const _InsightStat(label: 'Uptime', value: 'Active Now', icon: Icons.timer_outlined),
                                  Container(width: 1, height: 30, color: Colors.grey[200]),
                                  const _InsightStat(label: 'Sync', value: 'Real-time', icon: Icons.sync_rounded),
                                  Container(width: 1, height: 30, color: Colors.grey[200]),
                                  const _InsightStat(label: 'Protection', value: 'Multi-layer', icon: Icons.security_rounded),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
      
                      const SizedBox(height: 32),
                      
                      // MAIN ACTION CARDS
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MainActionCard(
                                title: 'Emergency SOS',
                                icon: Icons.emergency_rounded,
                                color: AppColors.emergency,
                                onTap: () {
                                  context.read<AlertProvider>().addEmergencyAlert();
                                  Navigator.of(context).pushNamed('/emergency');
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _MainActionCard(
                                title: 'Medications',
                                icon: Icons.medication_rounded,
                                color: AppColors.primary,
                                onTap: () => Navigator.of(context).pushNamed('/reminder'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MainActionCard(
                                 title: 'Memory Game',
                                 icon: Icons.psychology_rounded,
                                 color: AppColors.accent,
                                 onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MemoryGameScreen())),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _MainActionCard(
                                 title: 'Shared Lane',
                                 icon: Icons.photo_library_rounded,
                                 color: AppColors.info,
                                 onTap: () {},
                              ),
                            ),
                          ],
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
                                       color: (_isListening ? AppColors.success : AppColors.primary).withValues(alpha: 0.4),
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
                   padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
                   decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 25, offset: const Offset(0, -5))]
                   ),
                   child: SafeArea(
                     top: false,
                     child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                           const _PulsatingIndicator(color: AppColors.success),
                           const SizedBox(width: 12),
                           Text(
                              "AI SAFETY MONITORING ACTIVE",
                              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.success, letterSpacing: 1.2),
                           ),
                        ],
                     ),
                   ),
                ),
              ),

              // FALL CONFIRMATION OVERLAY
              if (sensorService.isFallPending)
                Container(
                  color: Colors.black.withValues(alpha: 0.85),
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
                          Text('FALL DETECTED!', style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                          const SizedBox(height: 15),
                          Text('Are you okay? We will notify your family in 15 seconds.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 20, color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w500)),
                          const SizedBox(height: 40),
                          GestureDetector(
                            onTap: () => sensorService.cancelFall(),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 30),
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [BoxShadow(color: AppColors.success.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 5)]
                              ),
                              child: Center(child: Text("I AM OKAY ✅", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white))),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text('Tap the button if you don\'t need help', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) => debugPrint('onStatus: $val'),
        onError: (val) => debugPrint('onError: $val'),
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

  void _showMoodCheckIn() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Text('How are you?', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MoodBtn(emoji: '😊', label: 'Happy', value: 10, color: Colors.amber, onTap: _saveMood),
                _MoodBtn(emoji: '😐', label: 'Okay', value: 5, color: Colors.blue, onTap: _saveMood),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MoodBtn(emoji: '😟', label: 'Anxious', value: 3, color: Colors.orange, onTap: _saveMood),
                _MoodBtn(emoji: '😢', label: 'Sad', value: 2, color: Colors.grey, onTap: _saveMood),
              ],
            ),
            const SizedBox(height: 20),
            TextButton(
               onPressed: () => Navigator.pop(context),
               child: Text('Close', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  void _saveMood(int value, String label) async {
    final patientId = context.read<SessionProvider>().session?.id;
    if (patientId == null) return;
    
    Navigator.pop(context);
    final success = await ProfileService.saveMood(patientId, {'value': value, 'label': label});
    if (success) {
      VoicePromptService().speak("I'm glad you shared that with me. I've noted it down for your family.", style: 'comforting');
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
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 24),
            Text('🛠️ Simulation & Debug', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            _SimButton(
              title: 'Trigger Mock Fall (35g)',
              icon: Icons.warning_rounded,
              color: AppColors.emergency,
              onTap: () { Navigator.pop(context); context.read<SensorService>().simulateFall(force: 35.0); },
            ),
            const SizedBox(height: 12),
            _SimButton(
              title: 'Simulate Safe Zone Exit',
              icon: Icons.location_off_rounded,
              color: AppColors.primary,
              onTap: () { Navigator.pop(context); context.read<LocationService>().simulateMovement(14.0, 78.0); },
            ),
            const SizedBox(height: 12),
            _SimButton(
              title: 'Mood Check-in UI',
              icon: Icons.mood_rounded,
              color: AppColors.success,
              onTap: () { Navigator.pop(context); _showMoodCheckIn(); },
            ),
          ],
        ),
      ),
    );
  }
}

class _MainActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MainActionCard({required this.title, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 8))],
          border: Border.all(color: color.withValues(alpha: 0.1), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 14),
            Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary), textAlign: TextAlign.center),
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
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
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
        Icon(icon, color: AppColors.primary.withValues(alpha: 0.6), size: 20),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _SimButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _SimButton({required this.title, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: 0.3)), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
            Icon(Icons.chevron_right_rounded, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}

class _MoodBtn extends StatelessWidget {
  final String emoji;
  final String label;
  final int value;
  final Color color;
  final Function(int, String) onTap;
  const _MoodBtn({required this.emoji, required this.label, required this.value, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(value, label),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 40))),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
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
      child: Container(width: 10, height: 10, decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle)),
    );
  }
}
