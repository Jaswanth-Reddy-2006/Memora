import 'package:flutter/foundation.dart';

enum TaskCategory { medicine, meal, exercise, checkup, other }

class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime scheduledTime;
  final TaskCategory category;
  bool isCompleted;
  bool isMissed;
  DateTime? completedAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledTime,
    required this.category,
    this.isCompleted = false,
    this.isMissed = false,
    this.completedAt,
  });

  String get formattedTime {
    final hour = scheduledTime.hour;
    final minute = scheduledTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:$minute $period';
  }

  String get categoryLabel {
    switch (category) {
      case TaskCategory.medicine:
        return 'Medicine';
      case TaskCategory.meal:
        return 'Meal';
      case TaskCategory.exercise:
        return 'Exercise';
      case TaskCategory.checkup:
        return 'Check-up';
      case TaskCategory.other:
        return 'Other';
    }
  }

  bool get isPending => !isCompleted && !isMissed;

  TaskModel copyWith({
    bool? isCompleted,
    bool? isMissed,
    DateTime? completedAt,
  }) {
    return TaskModel(
      id: id,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      category: category,
      isCompleted: isCompleted ?? this.isCompleted,
      isMissed: isMissed ?? this.isMissed,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

/// Seed data — today's mock task list
List<TaskModel> generateMockTasks() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return [
    TaskModel(
      id: 't1',
      title: 'Metformin 500mg',
      description: 'Take with a glass of water after breakfast',
      scheduledTime: today.add(const Duration(hours: 8)),
      category: TaskCategory.medicine,
    ),
    TaskModel(
      id: 't2',
      title: 'Morning Walk',
      description: '20-minute gentle walk around the block',
      scheduledTime: today.add(const Duration(hours: 9)),
      category: TaskCategory.exercise,
    ),
    TaskModel(
      id: 't3',
      title: 'Lunch',
      description: 'Have a nutritious meal. Avoid oily food.',
      scheduledTime: today.add(const Duration(hours: 12, minutes: 30)),
      category: TaskCategory.meal,
    ),
    TaskModel(
      id: 't4',
      title: 'Amlodipine 5mg',
      description: 'Take with afternoon meal',
      scheduledTime: today.add(const Duration(hours: 13)),
      category: TaskCategory.medicine,
    ),
    TaskModel(
      id: 't5',
      title: 'Evening Snack',
      description: 'Light snack — fruits or biscuits',
      scheduledTime: today.add(const Duration(hours: 16, minutes: 30)),
      category: TaskCategory.meal,
    ),
    TaskModel(
      id: 't6',
      title: 'Vitamin D3',
      description: 'Take with dinner',
      scheduledTime: today.add(const Duration(hours: 20)),
      category: TaskCategory.medicine,
    ),
  ];
}
