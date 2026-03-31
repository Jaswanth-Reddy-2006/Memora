import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/patient_profile.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/services/profile_service.dart';

class InsightsDashboardTab extends StatefulWidget {
  const InsightsDashboardTab({super.key});

  @override
  State<InsightsDashboardTab> createState() => _InsightsDashboardTabState();
}

class _InsightsDashboardTabState extends State<InsightsDashboardTab> {
  PatientProfileModel? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final patientId = context.read<SessionProvider>().session?.linkedPatientId;
    if (patientId == null) return;
    
    final profile = await ProfileService.getProfile(patientId);
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_profile == null) return _buildEmptyState();

    return RefreshIndicator(
      onRefresh: _fetchData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildMoodCard(),
          const SizedBox(height: 20),
          _buildGoalsCard(),
          const SizedBox(height: 20),
          _buildHabitsTriggersSection(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No deep insights yet',
            style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text('Complete the Care Wizard to see insights.', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[400])),
        ],
      ),
    );
  }

  Widget _buildMoodCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_rounded, color: AppColors.primary, size: 24),
              const SizedBox(width: 10),
              Text('Emotional Vibe', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Text('Calm & Balanced', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.success)),
                const SizedBox(height: 4),
                Text('Last 24 hours sentiment analysis', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 24),
                // Simple Mood Chart Placeholder
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (i) => Container(
                    width: 12,
                    height: (10 + (i * 15)) * (i % 2 == 0 ? 0.8 : 1.2),
                    decoration: BoxDecoration(
                      color: i == 6 ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )),
                ),
                const SizedBox(height: 12),
                Text('Progressive stability observed.', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsCard() {
    final goals = _profile!.dailyGoals;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily Goal Completion', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 20),
          _buildGoalItem('Medications', goals['medsCompleted'], goals['totalMeds'], AppColors.primary),
          const SizedBox(height: 16),
          _buildGoalItem('Steps (Goal: 1000)', goals['steps'], 1000, AppColors.success),
          const SizedBox(height: 16),
          _buildGoalItem('Hydration (Glasses)', goals['water'], 8, AppColors.info),
        ],
      ),
    );
  }

  Widget _buildGoalItem(String label, int current, int total, Color color) {
    double progress = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
            Text('$current / $total', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          backgroundColor: color.withValues(alpha: 0.1),
          valueColor: AlwaysStoppedAnimation(color),
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildHabitsTriggersSection() {
    return Column(
      children: [
        _buildInfoList('Known Habits', _profile!.habits, Icons.thumb_up_rounded, AppColors.success),
        const SizedBox(height: 20),
        _buildInfoList('Anxiety Triggers', _profile!.moodTriggers, Icons.warning_rounded, AppColors.emergency),
      ],
    );
  }

  Widget _buildInfoList(String title, List<String> items, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text('No $title listed.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map((it) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: Text(it, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
              )).toList(),
            ),
        ],
      ),
    );
  }
}
