import 'package:flutter/foundation.dart';
import 'api_client.dart';
import '../models/task_model.dart';
import 'activity_service.dart';
import 'database_service.dart';

class TaskService {
  static final _db = DatabaseService();

  static Future<List<TaskModel>> getTasks() async {
    // 1. Get from Cache first (Stale data)
    final cachedData = await _db.getTasks();
    List<TaskModel> cachedTasks = cachedData.map((t) => _fromCache(t)).toList();

    try {
      // 2. Fetch from Network
      final res = await ApiClient.get('/tasks');
      if (res.statusCode == 200) {
        final List data = res.data;
        final latestTasks = data.map((t) => fromJson(t)).toList();
        
        // 3. Update Cache in background
        await _db.clearTasks();
        for (var t in data) {
          await _db.insertTask(_toCache(t));
        }
        
        return latestTasks;
      }
    } catch (e) {
      debugPrint('Get tasks error (Falling back to cache): $e');
    }
    
    return cachedTasks;
  }

  static Future<TaskModel?> createTask(TaskModel task) async {
    try {
      final res = await ApiClient.post('/tasks', {
        'title': task.title,
        'description': task.description,
        'scheduledTime': task.scheduledTime.toIso8601String(),
        'category': task.category.name,
      });
      if (res.statusCode == 201) {
        final newTask = fromJson(res.data);
        await _db.insertTask(_toCache(res.data));
        return newTask;
      }
    } catch (e) {
      debugPrint('Create task error: $e');
    }
    return null;
  }

  static Future<bool> updateStatus(String id, String status, {String? actionLabel}) async {
    try {
      final res = await ApiClient.patch('/tasks/$id', {'status': status});
      if (res.statusCode == 200) {
        if (status == 'completed' && actionLabel != null) {
          ActivityService.updateActivity(actionLabel);
        }
        // Update local cache
        final taskData = res.data;
        await _db.insertTask(_toCache(taskData));
        return true;
      }
    } catch (e) {
      debugPrint('Update task error: $e');
    }
    return false;
  }

  static Map<String, dynamic> _toCache(Map<String, dynamic> json) {
    return {
      'id': json['_id'],
      'title': json['title'],
      'time': json['scheduledTime'],
      'status': json['status'],
    };
  }

  static TaskModel _fromCache(Map<String, dynamic> cache) {
    return TaskModel(
      id: cache['id'],
      title: cache['title'],
      description: '',
      scheduledTime: DateTime.parse(cache['time']).toLocal(),
      category: TaskCategory.other,
      isCompleted: cache['status'] == 'completed',
      isMissed: cache['status'] == 'missed',
    );
  }

  static TaskCategory _parseCategory(String name) {
    switch (name) {
      case 'medicine': return TaskCategory.medicine;
      case 'meal': return TaskCategory.meal;
      case 'exercise': return TaskCategory.exercise;
      case 'checkup': return TaskCategory.checkup;
      default: return TaskCategory.other;
    }
  }

  static TaskModel fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['_id'],
      title: json['title'],
      description: json['description'] ?? '',
      scheduledTime: DateTime.parse(json['scheduledTime']).toLocal(),
      category: _parseCategory(json['category']),
      isCompleted: json['status'] == 'completed',
      isMissed: json['status'] == 'missed',
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']).toLocal() : null,
    );
  }
}

