import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';

class TaskGuidanceScreen extends StatefulWidget {
  const TaskGuidanceScreen({super.key});

  @override
  State<TaskGuidanceScreen> createState() => _TaskGuidanceScreenState();
}

class _TaskGuidanceScreenState extends State<TaskGuidanceScreen> {
  int _currentStep = 0;
  bool _completed = false;

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Go to the kitchen',
      'description': 'Walk slowly and carefully to the kitchen area.',
      'icon': Icons.directions_walk_rounded,
    },
    {
      'title': 'Get your plate',
      'description': 'Take a clean plate from the cabinet above the sink.',
      'icon': Icons.dinner_dining_rounded,
    },
    {
      'title': 'Serve the food',
      'description': 'Take food from the pot and place it on your plate.',
      'icon': Icons.restaurant_rounded,
    },
    {
      'title': 'Sit at the table',
      'description': 'Carry your plate carefully and sit at the dining table.',
      'icon': Icons.chair_rounded,
    },
    {
      'title': 'Eat your meal',
      'description': 'Eat slowly and enjoy your meal. Drink water too!',
      'icon': Icons.local_dining_rounded,
    },
  ];

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
    } else {
      // Mark task complete in session
      context.read<SessionProvider>().markActive('Morning Meal Task');
      setState(() => _completed = true);
    }
  }

  void _repeat() => setState(() {
        _currentStep = 0;
        _completed = false;
      });

  @override
  Widget build(BuildContext context) {
    if (_completed) return _buildCompletionScreen(context);

    final step = _steps[_currentStep];
    final progress = (_currentStep + 1) / _steps.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text('Task Guidance'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // ── Progress ───────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: AppColors.divider,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  '${_currentStep + 1} / ${_steps.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Preparing Morning Meal',
              style: GoogleFonts.poppins(
                  fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),

            // ── Current step card ─────────────────────────
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, anim) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.3, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Container(
                key: ValueKey(_currentStep),
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4A56E2), Color(0xFF6A5AE0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(step['icon'] as IconData,
                          color: Colors.white, size: 44),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Step ${_currentStep + 1}',
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      step['title'] as String,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      step['description'] as String,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 16, color: Colors.white70, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ── Step list ─────────────────────────────────
            Expanded(
              child: ListView.builder(
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  final isActive = index == _currentStep;
                  final isDone = index < _currentStep;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.success
                                : isActive
                                    ? AppColors.primary
                                    : AppColors.divider,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDone
                                ? Icons.check_rounded
                                : isActive
                                    ? Icons.play_arrow_rounded
                                    : Icons.circle_outlined,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _steps[index]['title'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isActive
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── Buttons ───────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _repeat,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Repeat'),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 56)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _nextStep,
                    icon: Icon(_currentStep == _steps.length - 1
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded),
                    label: Text(_currentStep == _steps.length - 1
                        ? 'Finish!'
                        : 'Next Step'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 72),
                ),
                const SizedBox(height: 28),
                Text(
                  'Task Complete! 🎉',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Great job! You finished all 5 steps of the morning meal task.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('Back to Home'),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _repeat,
                  child: Text(
                    'Do it again',
                    style: GoogleFonts.poppins(
                        fontSize: 16, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
