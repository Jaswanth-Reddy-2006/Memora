import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';

class DailyRecapTab extends StatelessWidget {
  const DailyRecapTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Heartbeat',
                style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 28),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'AI-generated summary of your loved one\'s day.',
            style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 32),
          
          // The "Heartbeat" Card
          _buildHeartbeatCard(
            context,
            'Jaswanth has been having a very stable day. He completed his morning walk earlier than usual and showed positive emotional engagement during the photo session.',
            'Stable & Content',
            AppColors.success,
          ),
          
          const SizedBox(height: 32),
          
          Text('Key Metrics', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _StatMetric(label: 'Avg Mood', value: '8.2', icon: Icons.sentiment_satisfied_alt_rounded, color: AppColors.success)),
              const SizedBox(width: 12),
              Expanded(child: _StatMetric(label: 'Tasks', value: '5/6', icon: Icons.checklist_rtl_rounded, color: AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(child: _StatMetric(label: 'Social', value: '3', icon: Icons.people_rounded, color: AppColors.info)),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Behavioral Insight
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Text('AI Behavioral Insight', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Jaswanth responds best to "Cheerful" communication styles between 10 AM and 12 PM. Consider scheduling important conversations during this window.',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary, height: 1.5),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildHeartbeatCard(BuildContext context, String summary, String status, Color statusColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 25, offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(status, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w800, color: statusColor)),
              ),
              const Spacer(),
              Text('UPDATED 5M AGO', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.0)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            summary,
            style: GoogleFonts.poppins(fontSize: 16, height: 1.6, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.history_toggle_off_rounded, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text('Trend: Improving emotional stability', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatMetric({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
