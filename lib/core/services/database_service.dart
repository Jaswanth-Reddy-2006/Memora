import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;

  Future<Database?> get db async {
    if (identical(0, 0.0)) return null; // Simple web check if kIsWeb is not imported
    if (_db != null) return _db!;
    try {
      _db = await _initDB();
      return _db;
    } catch (e) {
      debugPrint('Database init error: $e');
      return null;
    }
  }


  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'memora.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id TEXT PRIMARY KEY,
            title TEXT,
            time TEXT,
            status TEXT,
            synced INTEGER DEFAULT 0
          )
        ''');
        
        await db.execute('''
          CREATE TABLE user_profile(
            id TEXT PRIMARY KEY,
            name TEXT,
            role TEXT,
            patientName TEXT
          )
        ''');
      },
    );
  }

  // Task Operations
  Future<void> insertTask(Map<String, dynamic> task) async {
    final database = await db;
    if (database == null) return;
    await database.insert('tasks', task, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    final database = await db;
    if (database == null) return [];
    return await database.query('tasks');
  }

  Future<void> clearTasks() async {
    final database = await db;
    if (database == null) return;
    await database.delete('tasks');
  }
}

