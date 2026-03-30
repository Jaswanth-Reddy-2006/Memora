import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/providers/task_provider.dart';
import '../../../core/providers/alert_provider.dart';
import '../../../core/widgets/info_card.dart';

class CaregiverDashboardScreen extends StatelessWidget {
  const CaregiverDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>().session;
    final taskP = context.watch<TaskProvider>();
    final alertP = context.watch<AlertProvider>();

    final lastActive = session?.lastActiveLabel ?? 'Just now';
    final lastTask = session?.lastCompletedTask ?? 'Nothing yet';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Caregiver Panel',
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColors.textSecondary),
                              ),
                              Text(
                                session?.name ?? 'Anjali Sharma',
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Stack(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [
                                  Color(0xFFF5A623),
                                  Color(0xFFE8901A)
                                ]),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.favorite_rounded,
                                  color: Colors.white, size: 24),
                            ),
                            if (alertP.activeCount > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: AppColors.emergency,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${alertP.activeCount}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Patient banner ───────────────────────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF5A623), Color(0xFFFFCC70)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_rounded,
                                color: Colors.white, size: 30),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Patient',
                                  style: GoogleFonts.poppins(
                                      fontSize: 13, color: Colors.white70),
                                ),
                                Text(
                                  session?.patientName ?? 'Rajesh Kumar',
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'Last active: $lastActive',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Active',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Overview',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // ── Status cards ────────────────────────────────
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
                    subtitle: alertP.activeCount > 0
                        ? 'Tap alerts tab for details'
                        : 'All clear!',
                    icon: Icons.notifications_rounded,
                    iconColor: alertP.activeCount > 0
                        ? AppColors.emergency
                        : AppColors.success,
                    badgeColor: alertP.activeCount > 0
                        ? AppColors.emergency
                        : null,
                  ),
                  const SizedBox(height: 12),
                    InfoCard(
                      title: "Today's Tasks",
                      value:
                          '${taskP.completedCount} / ${taskP.totalCount} Done',
                      subtitle:
                          '${taskP.pendingTasks.length} pending · ${taskP.missedTasks.length} missed',
                      icon: Icons.calendar_today_rounded,
                      iconColor: AppColors.primary,
                    ),
                    const SizedBox(height: 24),

                    // ── Safe Zone Configuration ───────────────
                    Text(
                      'Safe Zone Configuration',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SafeZoneSettings(),
                    const SizedBox(height: 24),


                  // ── Emergency Contacts ───────────────────
                  Text(
                    'Emergency Contacts',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.emergency.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        _EmergencyContact(
                          name: 'Dr. Aditi Verma',
                          role: 'Primary Physician',
                          phone: '+91 98765 43210',
                          icon: Icons.local_hospital_rounded,
                        ),
                        const Divider(height: 24),
                        _EmergencyContact(
                          name: 'Rahul Kumar',
                          role: 'Son',
                          phone: '+91 99887 76655',
                          icon: Icons.person_rounded,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),


                  // ── Quick actions ────────────────────────
                  Text(
                    'Quick Actions',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionBtn(
                          icon: Icons.add_alarm_rounded,
                          label: 'Add Task',
                          color: AppColors.primary,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionBtn(
                          icon: Icons.notifications_active_rounded,
                          label: 'Alerts',
                          color: alertP.activeCount > 0
                              ? AppColors.emergency
                              : AppColors.success,
                          onTap: () {},
                          badge: alertP.activeCount,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionBtn(
                          icon: Icons.location_on_rounded,
                          label: 'Location',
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
        ),
      ),
    );
  }
}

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
          color: color.withOpacity(0.1),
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
            color: AppColors.primary.withOpacity(0.1),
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
            color: Colors.black.withOpacity(0.04),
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
              inactiveTrackColor: AppColors.primary.withOpacity(0.2),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withOpacity(0.1),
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


