import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/scan_model.dart';
import '../models/season_model.dart';
import '../models/activity_model.dart';
import '../models/weather_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  // Table Names
  static const String tableScans = 'scans';
  static const String tableSeasons = 'durian_seasons';
  static const String tableActivityLogs = 'activity_logs';
  static const String tableWeatherCache = 'weather_cache';

  // Stream to notify listeners of database changes
  final _changeController = StreamController<void>.broadcast();
  Stream<void> get onDatabaseChanged => _changeController.stream;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'durian_scans.db');
    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableScans(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_path TEXT,
        label TEXT,
        confidence REAL,
        timestamp INTEGER,
        note TEXT
      )
    ''');

    await _createSeasonsTable(db);
    await _createActivityLogsTable(db);
    await _createWeatherCacheTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSeasonsTable(db);
    }
    if (oldVersion < 3) {
      await _createActivityLogsTable(db);
    }
    if (oldVersion < 4) {
      await _createWeatherCacheTable(db);
    }
  }

  Future<void> _createSeasonsTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableSeasons(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        flowering_date INTEGER,
        is_active INTEGER
      )
    ''');
  }

  Future<void> _createActivityLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableActivityLogs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_type TEXT,
        input_name TEXT,
        quantity REAL,
        unit TEXT,
        timestamp INTEGER,
        notes TEXT
      )
    ''');
  }

  Future<void> _createWeatherCacheTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableWeatherCache(
        id INTEGER PRIMARY KEY,
        temperature REAL,
        humidity REAL,
        timestamp INTEGER
      )
    ''');
  }

  // --- Helper for safe DB operations ---
  Future<T> _safeDbOp<T>(Future<T> Function() operation, T defaultValue) async {
    try {
      return await operation();
    } catch (e) {
      debugPrint("Database Error: $e");
      return defaultValue;
    }
  }

  // Create
  Future<int> insertScan(ScanModel scan) async {
    return _safeDbOp(() async {
      Database db = await database;
      int id = await db.insert(tableScans, scan.toMap());
      _changeController.add(null);
      return id;
    }, -1);
  }

  // Read All
  Future<List<ScanModel>> getScans() async {
    return _safeDbOp(() async {
      Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        tableScans,
        orderBy: 'timestamp DESC',
      );
      return List.generate(maps.length, (i) {
        return ScanModel.fromMap(maps[i]);
      });
    }, []);
  }

  // Update
  Future<int> updateScan(ScanModel scan) async {
    return _safeDbOp(() async {
      Database db = await database;
      int rows = await db.update(
        tableScans,
        scan.toMap(),
        where: 'id = ?',
        whereArgs: [scan.id],
      );
      _changeController.add(null);
      return rows;
    }, 0);
  }

  // Delete
  Future<int> deleteScan(int id) async {
    return _safeDbOp(() async {
      Database db = await database;
      int rows = await db.delete(tableScans, where: 'id = ?', whereArgs: [id]);
      _changeController.add(null);
      return rows;
    }, 0);
  }

  // Delete All
  Future<int> deleteAllScans() async {
    return _safeDbOp(() async {
      Database db = await database;
      int rows = await db.delete(tableScans);
      _changeController.add(null);
      return rows;
    }, 0);
  }

  // --- Season Methods ---

  Future<int> insertSeason(SeasonModel season) async {
    return _safeDbOp(() async {
      Database db = await database;
      // Deactivate other seasons if this one is active
      if (season.isActive) {
        await db.update(
          tableSeasons,
          {'is_active': 0},
          where: 'is_active = ?',
          whereArgs: [1],
        );
      }
      int id = await db.insert(tableSeasons, season.toMap());
      _changeController.add(null);
      return id;
    }, -1);
  }

  Future<SeasonModel?> getCurrentSeason() async {
    return _safeDbOp(() async {
      Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        tableSeasons,
        where: 'is_active = ?',
        whereArgs: [1],
        limit: 1,
      );
      if (maps.isNotEmpty) {
        return SeasonModel.fromMap(maps.first);
      }
      return null;
    }, null);
  }

  Future<int> updateSeason(SeasonModel season) async {
    return _safeDbOp(() async {
      Database db = await database;
      // Deactivate other seasons if this one is set to active
      if (season.isActive) {
        await db.update(
          tableSeasons,
          {'is_active': 0},
          where: 'id != ?',
          whereArgs: [season.id],
        );
      }
      int rows = await db.update(
        tableSeasons,
        season.toMap(),
        where: 'id = ?',
        whereArgs: [season.id],
      );
      _changeController.add(null);
      return rows;
    }, 0);
  }

  // --- Activity Log Methods ---

  Future<int> insertActivity(ActivityModel activity) async {
    return _safeDbOp(() async {
      Database db = await database;
      int id = await db.insert(tableActivityLogs, activity.toMap());
      _changeController.add(null);
      return id;
    }, -1);
  }

  Future<List<ActivityModel>> getActivities() async {
    return _safeDbOp(() async {
      Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        tableActivityLogs,
        orderBy: 'timestamp DESC',
      );
      return List.generate(maps.length, (i) {
        return ActivityModel.fromMap(maps[i]);
      });
    }, []);
  }

  // --- Weather Cache Methods ---

  Future<void> cacheWeather(WeatherModel weather) async {
    await _safeDbOp(() async {
      Database db = await database;
      // Always replace the row with id=0 (Single Source of Truth)
      await db.insert(
        tableWeatherCache,
        weather.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return 1; // Dummy return
    }, 0);
  }

  Future<WeatherModel?> getCachedWeather() async {
    return _safeDbOp(() async {
      Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        tableWeatherCache,
        where: 'id = ?',
        whereArgs: [0],
      );
      if (maps.isNotEmpty) {
        return WeatherModel.fromMap(maps.first);
      }
      return null;
    }, null);
  }

  void dispose() {
    _changeController.close();
  }
}
