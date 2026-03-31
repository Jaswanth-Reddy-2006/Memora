import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/patient_profile.dart';
import '../../../core/services/profile_service.dart';
import '../../../core/providers/session_provider.dart';

class PatientOnboardingWizard extends StatefulWidget {
  final PatientProfileModel? existingProfile;
  final VoidCallback onComplete;

  const PatientOnboardingWizard({super.key, this.existingProfile, required this.onComplete});

  @override
  State<PatientOnboardingWizard> createState() => _PatientOnboardingWizardState();
}

class _PatientOnboardingWizardState extends State<PatientOnboardingWizard> {
  int _currentStep = 0;
  bool _isSaving = false;

  // Form Controllers
  final _dailyRoutineCtrl = TextEditingController();
  final _medicalConditionsCtrl = TextEditingController();
  final _behaviorPatternsCtrl = TextEditingController();
  final _specialNotesCtrl = TextEditingController();
  
  // List-based fields
  final List<String> _habits = [];
  final List<String> _moodTriggers = [];
  String _assistantStyle = 'comforting';
  
  final _habitCtrl = TextEditingController();
  final _triggerCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingProfile != null) {
      _dailyRoutineCtrl.text = widget.existingProfile!.dailyRoutine;
      _medicalConditionsCtrl.text = widget.existingProfile!.medicalConditions.join(', ');
      _behaviorPatternsCtrl.text = widget.existingProfile!.behaviorPatterns;
      _specialNotesCtrl.text = widget.existingProfile!.specialNotes;
      _habits.addAll(widget.existingProfile!.habits);
      _moodTriggers.addAll(widget.existingProfile!.moodTriggers);
      _assistantStyle = widget.existingProfile!.assistantStyle;
    }
  }

  Future<void> _save() async {
    final session = context.read<SessionProvider>().session;
    if (session?.linkedPatientId == null) return;

    setState(() => _isSaving = true);

    final data = {
      'patientId': session!.linkedPatientId,
      'dailyRoutine': _dailyRoutineCtrl.text,
      'medicalConditions': _medicalConditionsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      'behaviorPatterns': _behaviorPatternsCtrl.text,
      'specialNotes': _specialNotesCtrl.text,
      'habits': _habits,
      'moodTriggers': _moodTriggers,
      'assistantStyle': _assistantStyle,
    };

    final result = await ProfileService.saveQuestionnaire(data);

    if (mounted) {
      setState(() => _isSaving = false);
      if (result != null) {
        widget.onComplete();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save profile. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Care Personalization', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
      ),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 3) {
            setState(() => _currentStep++);
          } else {
            _save();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep--);
          }
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : details.onStepContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSaving 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(_currentStep == 3 ? 'Complete Setup' : 'Next Step'),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Back'),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            isActive: _currentStep >= 0,
            title: const Text('Basics'),
            content: Column(
              children: [
                _buildTextField('Daily Routine', 'What is their typical day like?', _dailyRoutineCtrl, maxLines: 3),
                const SizedBox(height: 16),
                _buildTextField('Behavioral Patterns', 'Any specific habits or quirks?', _behaviorPatternsCtrl, maxLines: 3),
              ],
            ),
          ),
          Step(
            isActive: _currentStep >= 1,
            title: const Text('Safety'),
            content: Column(
              children: [
                _buildListInput('Safe Habits', 'Add things they love (e.g. "Morning tea", "Garden walks")', _habitCtrl, _habits),
                const SizedBox(height: 24),
                _buildListInput('Mood Triggers', 'Add things that cause anxiety (e.g. "Loud noises")', _triggerCtrl, _moodTriggers),
              ],
            ),
          ),
          Step(
            isActive: _currentStep >= 2,
            title: const Text('AI Tone'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assistant Personality',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose how the AI should speak to your loved one.',
                  style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                _buildStyleOption('comforting', 'Comforting & Gentle', 'Best for anxiety and nighttime support.', Icons.favorite_rounded),
                const SizedBox(height: 12),
                _buildStyleOption('cheerful', 'Cheerful & Encouraging', 'Best for motivation and daily exercise.', Icons.wb_sunny_rounded),
                const SizedBox(height: 12),
                _buildStyleOption('professional', 'Direct & Task-Oriented', 'Best for medication and safety reminders.', Icons.security_rounded),
              ],
            ),
          ),
          Step(
            isActive: _currentStep >= 3,
            title: const Text('Finish'),
            content: Column(
              children: [
                Icon(Icons.verified_user_rounded, size: 80, color: AppColors.success),
                const SizedBox(height: 16),
                Text(
                  'Ready to Personalize!',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'These settings will help the AI understand your loved one better and provide safer, more emotional care.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController ctrl, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildListInput(String label, String hint, TextEditingController ctrl, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                if (ctrl.text.isNotEmpty) {
                  setState(() {
                    items.add(ctrl.text);
                    ctrl.clear();
                  });
                }
              },
              icon: const Icon(Icons.add_circle, color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: items.map((item) => Chip(
            label: Text(item, style: const TextStyle(fontSize: 12)),
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onDeleted: () => setState(() => items.remove(item)),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildStyleOption(String value, String title, String desc, IconData icon) {
    bool isSelected = _assistantStyle == value;
    return GestureDetector(
      onTap: () => setState(() => _assistantStyle = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[200]!,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : Colors.grey[400], size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: isSelected ? AppColors.primary : AppColors.textPrimary)),
                  Text(desc, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
