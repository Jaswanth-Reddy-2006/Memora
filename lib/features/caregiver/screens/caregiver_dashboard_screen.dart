import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/models/user_session.dart';
import '../../../core/providers/task_provider.dart';
import '../../../core/providers/alert_provider.dart';
import '../../../core/widgets/info_card.dart';
import '../widgets/patient_map_widget.dart';

import 'memory_hub_screen.dart';
import 'patient_onboarding_wizard.dart';
import 'people_management_screen.dart';
import '../widgets/daily_recap_tab.dart';
import '../widgets/insights_dashboard_tab.dart';

class CaregiverDashboardScreen extends StatefulWidget {
  const CaregiverDashboardScreen({super.key});

  @override
  State<CaregiverDashboardScreen> createState() => _CaregiverDashboardScreenState();
}

class _CaregiverDashboardScreenState extends State<CaregiverDashboardScreen> {
  bool _isLoading = false;

  void _logout() {
    context.read<SessionProvider>().logout();
    Navigator.of(context).pushNamedAndRemoveUntil('/role-selection', (route) => false);
  }

  Future<void> _fetchSession() async {
    setState(() => _isLoading = true);
    // Refresh session logic could go here if needed
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>().session;
    final alertP = context.watch<AlertProvider>();
    final isLinked = context.watch<SessionProvider>().isLinked;

    return PopScope(
      canPop: false,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    _buildTopHeader(context, session, alertP),
                    Container(
                      color: Colors.white,
                      child: TabBar(
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.textSecondary,
                        indicatorColor: AppColors.primary,
                        indicatorWeight: 3,
                        labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 11),
                        tabs: const [
                          Tab(text: 'Activity Feed'),
                          Tab(text: 'Insights'),
                          Tab(text: 'Heartbeat'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildActivityTab(context, session),
                          InsightsDashboardTab(),
                          DailyRecapTab(),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, UserSession? session, AlertProvider alertP) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Caregiver Panel',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                ),
                Text(
                  session?.name ?? 'Caregiver',
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_suggest_rounded, color: AppColors.primary),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => PatientOnboardingWizard(onComplete: _fetchSession))
            ),
            tooltip: 'Personalize Care',
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary),
            onPressed: _logout,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTab(BuildContext context, UserSession? session) {
    final alertP = context.watch<AlertProvider>();
    final taskP = context.watch<TaskProvider>();
    final isLinked = context.watch<SessionProvider>().isLinked;
    final lastActive = session?.lastActiveLabel ?? 'Just now';
    final lastTask = session?.lastCompletedTask ?? 'Nothing yet';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isLinked) 
                  _buildUnlinkedState(context)
                else ...[
                   _buildPatientStatusCard(session, lastActive),
                   const SizedBox(height: 24),
                   Text('Live Location', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                   const SizedBox(height: 12),
                   PatientMapWidget(
                      lat: 12.9716, 
                      lng: 77.5946,
                      patientName: session?.patientName ?? 'Patient', 
                   ),
                ],
              ],
            ),
          ),
        ),
        if (isLinked) ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                InfoCard(
                  title: 'Patient Status',
                  value: 'Stable & Active',
                  subtitle: 'Last active: $lastActive',
                  icon: Icons.favorite_rounded,
                  iconColor: AppColors.success,
                  badgeColor: AppColors.success,
                ),
                const SizedBox(height: 12),
                InfoCard(
                  title: 'Last Activity',
                  value: lastTask,
                  subtitle: lastActive,
                  icon: Icons.history_rounded,
                  iconColor: AppColors.accent,
                ),
                const SizedBox(height: 12),
                InfoCard(
                  title: 'Active Alerts',
                  value: '${alertP.activeCount} Alert${alertP.activeCount != 1 ? "s" : ""}',
                  subtitle: alertP.activeCount > 0 ? 'Urgent attention needed' : 'All clear',
                  icon: Icons.notifications_rounded,
                  iconColor: alertP.activeCount > 0 ? AppColors.emergency : AppColors.success,
                ),
                const SizedBox(height: 24),
                Text('Quick Actions', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionBtn(
                        icon: Icons.people_outline_rounded,
                        label: 'Social Circle',
                        color: AppColors.primary,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => PeopleManagementScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionBtn(
                        icon: Icons.notifications_active_rounded,
                        label: 'History',
                        color: AppColors.info,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPatientStatusCard(UserSession? session, String lastActive) {
     return Container(
       padding: const EdgeInsets.all(20),
       decoration: BoxDecoration(
         gradient: const LinearGradient(
           colors: [Color(0xFFF5A623), Color(0xFFFFCC70)],
           begin: Alignment.topLeft,
           end: Alignment.bottomRight,
         ),
         borderRadius: BorderRadius.circular(22),
         boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 6))],
       ),
       child: Row(
         children: [
           Container(
             width: 50, height: 50,
             decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), shape: BoxShape.circle),
             child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
           ),
           const SizedBox(width: 16),
           Expanded(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Text('Linked Patient', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
                 Text(session?.patientName ?? 'Unlinked', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                 Text('Pinged: $lastActive', style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70)),
               ],
             ),
           ),
         ],
       ),
     );
  }

  Widget _buildUnlinkedState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.person_add_rounded, color: AppColors.primary, size: 48),
          const SizedBox(height: 16),
          Text('Link to Patient', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('You need to pair your account to start caregiving.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushNamed('/pairing'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Pair Now'),
          ),
        ],
      ),
    );
  }
}

// ── REUSED SMALL COMPONENTS ────────────────────────────────

class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final int badge;

  const _QuickActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 28),
                if (badge > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AppColors.emergency,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.white, width: 1),
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyContact extends StatelessWidget {
  final String name;
  final String role;
  final String phone;
  final IconData icon;

  const _EmergencyContact({
    required this.name,
    required this.role,
    required this.phone,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                role,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.phone_rounded, color: AppColors.success, size: 22),
          onPressed: () {},
        ),
      ],
    );
  }
}

class _SafeZoneSettings extends StatefulWidget {
  @override
  State<_SafeZoneSettings> createState() => _SafeZoneSettingsState();
}

class _SafeZoneSettingsState extends State<_SafeZoneSettings> {
  double _radius = 500;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Radius: ${_radius.toInt()}m',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_isSaving)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primary.withValues(alpha: 0.2),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: Slider(
              value: _radius,
              min: 100,
              max: 2000,
              divisions: 19,
              onChanged: (val) => setState(() => _radius = val),
              onChangeEnd: (val) async {
                setState(() => _isSaving = true);
                final success = await context.read<SessionProvider>().updateSafeZone(val);
                if (mounted) {
                  setState(() => _isSaving = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Safe zone updated!' : 'Update failed'),
                      backgroundColor: success ? AppColors.success : AppColors.emergency,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),
          ),
          Text(
            'Adjust the safe monitoring distance for the patient.',
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}


