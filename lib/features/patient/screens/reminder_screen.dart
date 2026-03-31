import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/task_model.dart';
import '../../../core/providers/task_provider.dart';

class ReminderScreen extends StatelessWidget {
  const ReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskP = context.watch<TaskProvider>();
    final medicines =
        taskP.tasks.where((t) => t.category == TaskCategory.medicine).toList()
          ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

    final pending = medicines.where((t) => t.isPending).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text('Medicine Reminders'),
        actions: [
          if (pending > 0)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.emergency.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                '$pending pending',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emergency,
                ),
              ),
            ),
        ],
      ),
      body: medicines.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 72),
                  const SizedBox(height: 16),
                  Text(
                    'All medicines taken! 🎉',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: medicines.isEmpty
                          ? 0
                          : medicines
                                  .where((t) => t.isCompleted)
                                  .length /
                              medicines.length,
                      minHeight: 10,
                      backgroundColor: AppColors.divider,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.success),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${medicines.where((t) => t.isCompleted).length} of ${medicines.length} medicines taken',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.separated(
                      itemCount: medicines.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (ctx, index) {
                        final med = medicines[index];
                        return _MedicineCard(task: med);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  final TaskModel task;
  const _MedicineCard({required this.task});

  static const _colors = [
    AppColors.btnMedicineIcon,
    AppColors.primary,
    AppColors.accent,
    AppColors.info,
  ];

  Color get _color {
    final idx = task.id.hashCode.abs() % _colors.length;
    return _colors[idx];
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    final isDone = task.isCompleted;
    final isMissed = task.isMissed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.btnMedicineBg
            : isMissed
                ? AppColors.btnEmergencyBg
                : AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDone || isMissed
            ? []
            : [
                BoxShadow(
                  color: color.withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
        border: isDone
            ? Border.all(color: AppColors.success, width: 2)
            : isMissed
                ? Border.all(color: AppColors.emergency.withValues(alpha: 0.4), width: 1.5)
                : Border.all(color: color.withValues(alpha: 0.15), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.medication_liquid_rounded, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      task.formattedTime,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (isMissed)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '⚠️ Missed',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.emergency,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (!isMissed)
            GestureDetector(
              onTap: isDone
                  ? null
                  : () {
                      context.read<TaskProvider>().completeTask(task.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '✅ ${task.title} marked as taken!',
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isDone ? AppColors.success : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDone ? AppColors.success : AppColors.divider,
                    width: 2,
                  ),
                  boxShadow: isDone
                      ? [
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : Icons.circle_outlined,
                  color: isDone ? Colors.white : AppColors.divider,
                  size: 26,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
