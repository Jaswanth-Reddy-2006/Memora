import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/services/profile_service.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final _routineCtrl = TextEditingController();
  final _conditionsCtrl = TextEditingController();
  final _behaviorCtrl = TextEditingController();
  final _peopleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  // Medication entries
  final List<Map<String, String>> _meds = [];
  final _medNameCtrl = TextEditingController();
  final _medDoseCtrl = TextEditingController();
  final _medTimeCtrl = TextEditingController();

  int _step = 0;
  bool _isLoading = false;

  @override
  void dispose() {
    _routineCtrl.dispose();
    _conditionsCtrl.dispose();
    _behaviorCtrl.dispose();
    _peopleCtrl.dispose();
    _notesCtrl.dispose();
    _medNameCtrl.dispose();
    _medDoseCtrl.dispose();
    _medTimeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final session = context.read<SessionProvider>().session;
    if (session == null) return;

    final patientId = session.linkedPatientId ?? session.id;

    setState(() => _isLoading = true);

    final result = await ProfileService.saveQuestionnaire({
      'patientId': patientId,
      'dailyRoutine': _routineCtrl.text.trim(),
      'medicalConditions': _conditionsCtrl.text.trim().split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'medicationSchedule': _meds,
      'behaviorPatterns': _behaviorCtrl.text.trim(),
      'importantPeople': _peopleCtrl.text.trim().split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'specialNotes': _notesCtrl.text.trim(),
    });

    setState(() => _isLoading = false);

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile saved successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    }
  }

  void _addMed() {
    if (_medNameCtrl.text.trim().isEmpty) return;
    setState(() {
      _meds.add({
        'name': _medNameCtrl.text.trim(),
        'dosage': _medDoseCtrl.text.trim(),
        'time': _medTimeCtrl.text.trim(),
        'frequency': 'daily',
      });
      _medNameCtrl.clear();
      _medDoseCtrl.clear();
      _medTimeCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      _buildStep('Daily Routine', 'Describe the patient\'s typical day', Icons.schedule_rounded, _routineCtrl, 'e.g. Wakes at 7am, breakfast at 8am, walk at 9am...', maxLines: 4),
      _buildMedStep(),
      _buildStep('Medical Conditions', 'List conditions separated by commas', Icons.medical_information_rounded, _conditionsCtrl, 'e.g. Alzheimer\'s, Diabetes, Hypertension'),
      _buildStep('Behavior Patterns', 'Describe common behaviors or triggers', Icons.psychology_rounded, _behaviorCtrl, 'e.g. Gets anxious in the evening, prefers quiet spaces...', maxLines: 4),
      _buildStep('Important People', 'Names separated by commas', Icons.people_rounded, _peopleCtrl, 'e.g. Rahul, Dr. Sharma, Priya'),
      _buildStep('Special Notes', 'Anything else we should know', Icons.note_rounded, _notesCtrl, 'e.g. Allergic to peanuts, loves old Hindi songs', maxLines: 3),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Patient Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: List.generate(steps.length, (i) => Expanded(
                child: Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i <= _step ? AppColors.primary : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )),
            ),
          ),
          Text(
            'Step ${_step + 1} of ${steps.length}',
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: steps[_step],
            ),
          ),

          // Navigation
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Text('Back', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    ),
                  ),
                if (_step > 0) const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () {
                      if (_step < steps.length - 1) {
                        setState(() => _step++);
                      } else {
                        _submit();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _step == steps.length - 1 ? AppColors.success : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _isLoading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(
                          _step == steps.length - 1 ? 'Save Profile' : 'Next',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(String title, String subtitle, IconData icon, TextEditingController ctrl, String hint, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text(subtitle, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          style: GoogleFonts.poppins(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildMedStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.medication_rounded, color: AppColors.primary, size: 28),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Medications', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text('Add each medication', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Existing meds
        ..._meds.asMap().entries.map((e) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.btnMedicineBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${e.value['name']} — ${e.value['dosage']} at ${e.value['time']}',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _meds.removeAt(e.key)),
                child: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
              ),
            ],
          ),
        )),
        const SizedBox(height: 12),
        // Add new med
        Row(
          children: [
            Expanded(child: _smallField(_medNameCtrl, 'Med name')),
            const SizedBox(width: 8),
            Expanded(child: _smallField(_medDoseCtrl, 'Dosage')),
            const SizedBox(width: 8),
            Expanded(child: _smallField(_medTimeCtrl, 'Time')),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _addMed,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _smallField(TextEditingController ctrl, String hint) {
    return TextFormField(
      controller: ctrl,
      style: GoogleFonts.poppins(fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
      ),
    );
  }
}
