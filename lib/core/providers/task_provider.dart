import 'dart:async';
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';
import 'alert_provider.dart';
import 'session_provider.dart';
import '../services/socket_service.dart';


class TaskProvider extends ChangeNotifier {
  final AlertProvider _alertProvider;
  final SessionProvider _sessionProvider;

  List<TaskModel> _tasks = [];
  bool _isLoading = false;

  TaskProvider(this._alertProvider, this._sessionProvider) {
    if (_sessionProvider.isLoggedIn) {
      fetchTasks();
      _setupSocketListener();
    }
  }

  void _setupSocketListener() {
    SocketService().on('task_update', (data) {
      final updatedTask = TaskService.fromJson(data);
      final idx = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (idx != -1) {
        _tasks[idx] = updatedTask;
        notifyListeners();
      }
    });

    SocketService().on('new_task', (data) {
      final newTask = TaskService.fromJson(data);
      if (!_tasks.any((t) => t.id == newTask.id)) {
        _tasks.add(newTask);
        notifyListeners();
      }
    });
  }


  bool get isLoading => _isLoading;
  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  List<TaskModel> get pendingTasks =>
      _tasks.where((t) => t.isPending).toList()
        ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

  List<TaskModel> get completedTasks => _tasks.where((t) => t.isCompleted).toList();
  List<TaskModel> get missedTasks => _tasks.where((t) => t.isMissed).toList();
  List<TaskModel> get medicineTasks => _tasks.where((t) => t.category == TaskCategory.medicine).toList();

  int get completedCount => completedTasks.length;
  int get totalCount => _tasks.length;

  TaskModel? get nextPendingTask {
    final now = DateTime.now();
    final upcoming = pendingTasks.where((t) => t.scheduledTime.isAfter(now)).toList();
    return upcoming.isEmpty ? pendingTasks.firstOrNull : upcoming.first;
  }

  String get nextTaskLabel {
    final next = nextPendingTask;
    if (next == null) return 'All done for today! 🎉';
    return '${next.title} at ${next.formattedTime}';
  }
  Future<void> fetchTasks() async {
    _isLoading = true;

    notifyListeners();

    // 1. Initial Load from Cache (Immediate)
    final cached = await TaskService.getTasks();
    if (cached.isNotEmpty) {
      _tasks = cached;
      _isLoading = false;
      notifyListeners();
    }

    // 2. Fetch fresh data (Background)
    final fresh = await TaskService.getTasks();
    if (fresh.isNotEmpty) {
      _tasks = fresh;
    }
    
    _isLoading = false;
    notifyListeners();
  }


  Future<void> completeTask(String id, {String? label}) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;

    final actionLabel = label ?? _tasks[idx].title;
    final success = await TaskService.updateStatus(id, 'completed', actionLabel: actionLabel);

    if (success) {
      _tasks[idx] = _tasks[idx].copyWith(isCompleted: true, completedAt: DateTime.now());
      _sessionProvider.markActive(actionLabel);
      notifyListeners();
    }
  }

  Future<void> addTask(TaskModel task) async {
    final created = await TaskService.createTask(task);
    if (created != null) {
      _tasks.add(created);
      notifyListeners();
    }
  }

  Future<void> toggleTask(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    
    if (_tasks[idx].isCompleted) {
      final success = await TaskService.updateStatus(id, 'pending');
      if (success) {
        _tasks[idx] = _tasks[idx].copyWith(isCompleted: false, completedAt: null);
        notifyListeners();
      }
    } else {
      await completeTask(id);
    }
  }
}
