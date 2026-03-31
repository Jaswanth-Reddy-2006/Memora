import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/task_model.dart';
import '../../../core/providers/task_provider.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _taskCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  TaskCategory _selectedCategory = TaskCategory.medicine;

  @override
  void dispose() {
    _taskCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Color _categoryColor(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.medicine:
        return AppColors.btnMedicineIcon;
      case TaskCategory.meal:
        return AppColors.accent;
      case TaskCategory.exercise:
        return AppColors.info;
      case TaskCategory.checkup:
        return AppColors.primary;
      case TaskCategory.other:
        return AppColors.textSecondary;
    }
  }

  IconData _categoryIcon(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.medicine:
        return Icons.medication_rounded;
      case TaskCategory.meal:
        return Icons.restaurant_rounded;
      case TaskCategory.exercise:
        return Icons.directions_run_rounded;
      case TaskCategory.checkup:
        return Icons.medical_services_rounded;
      case TaskCategory.other:
        return Icons.task_rounded;
    }
  }

  void _addTask(BuildContext context) {
    final name = _taskCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a task name',
              style: GoogleFonts.poppins(fontSize: 14)),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    final now = DateTime.now();
    final scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final task = TaskModel(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      title: name,
      description:
          _descCtrl.text.trim().isEmpty ? name : _descCtrl.text.trim(),
      scheduledTime: scheduledTime,
      category: _selectedCategory,
    );
    context.read<TaskProvider>().addTask(task);
    _taskCtrl.clear();
    _descCtrl.clear();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Task "$name" added!',
            style: GoogleFonts.poppins(fontSize: 14)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (modalCtx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                MediaQuery.of(modalCtx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Add New Task',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _taskCtrl,
                  style: GoogleFonts.poppins(
                      fontSize: 16, color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Task name',
                    prefixIcon: Icon(Icons.task_alt_rounded,
                        color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descCtrl,
                  style: GoogleFonts.poppins(
                      fontSize: 16, color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    prefixIcon: Icon(Icons.notes_rounded,
                        color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 16),
                // Time picker
                GestureDetector(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: modalCtx,
                      initialTime: _selectedTime,
                      builder: (ctx, child) => Theme(
                        data: Theme.of(ctx).copyWith(
                          colorScheme: const ColorScheme.light(
                              primary: AppColors.primary),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) {
                      setModalState(() => _selectedTime = picked);
                      setState(() => _selectedTime = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F2FF),
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: AppColors.divider, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 12),
                        Text(
                          _selectedTime.format(modalCtx),
                          style: GoogleFonts.poppins(
                              fontSize: 16, color: AppColors.textPrimary),
                        ),
                        const Spacer(),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Category',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: TaskCategory.values.map((cat) {
                    final selected = _selectedCategory == cat;
                    final color = _categoryColor(cat);
                    return GestureDetector(
                      onTap: () {
                        setModalState(() => _selectedCategory = cat);
                        setState(() => _selectedCategory = cat);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? color
                              : color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          cat.name[0].toUpperCase() + cat.name.substring(1),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : color,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _addTask(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Save Task'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskP = context.watch<TaskProvider>();
    final tasks = taskP.tasks.toList()
      ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Add Task',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Schedule',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Today — ${_todayLabel()}',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),

              // Progress summary
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF4A56E2), Color(0xFF6A5AE0)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${taskP.completedCount} / ${taskP.totalCount} completed',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: taskP.totalCount == 0
                                  ? 0
                                  : taskP.completedCount / taskP.totalCount,
                              minHeight: 8,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.3),
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        Text(
                          '${taskP.missedTasks.length}',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Missed',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Text(
                          'No tasks yet. Add one!',
                          style: GoogleFonts.poppins(
                              fontSize: 16, color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: tasks.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (ctx, index) {
                          final task = tasks[index];
                          final color = _categoryColor(task.category);
                          return GestureDetector(
                            onTap: () {
                              if (!task.isMissed) {
                                taskP.toggleTask(task.id);
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: task.isCompleted
                                    ? AppColors.btnMedicineBg
                                    : task.isMissed
                                        ? AppColors.btnEmergencyBg
                                        : AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: task.isCompleted
                                      ? AppColors.success.withValues(alpha: 0.3)
                                      : task.isMissed
                                          ? AppColors.emergency
                                              .withValues(alpha: 0.3)
                                          : color.withValues(alpha: 0.15),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                        _categoryIcon(task.category),
                                        color: color,
                                        size: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          task.title,
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                            decoration: task.isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                                Icons.access_time_rounded,
                                                size: 13,
                                                color:
                                                    AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Text(
                                              task.formattedTime,
                                              style: GoogleFonts.poppins(
                                                  fontSize: 13,
                                                  color: AppColors
                                                      .textSecondary),
                                            ),
                                            if (task.isMissed) ...[
                                              const SizedBox(width: 8),
                                              Text(
                                                '⚠️ Missed',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.emergency,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    task.isCompleted
                                        ? Icons.check_circle_rounded
                                        : task.isMissed
                                            ? Icons.cancel_rounded
                                            : Icons.radio_button_unchecked_rounded,
                                    color: task.isCompleted
                                        ? AppColors.success
                                        : task.isMissed
                                            ? AppColors.emergency
                                            : AppColors.divider,
                                    size: 26,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const days = [
      'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
    ];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}
