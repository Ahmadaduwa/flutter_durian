import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/scan_model.dart';
import '../models/season_model.dart';
import '../models/activity_model.dart';
import '../models/weather_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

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
      CREATE TABLE scans(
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
      CREATE TABLE durian_seasons(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        flowering_date INTEGER,
        is_active INTEGER
      )
    ''');
  }

  Future<void> _createActivityLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE activity_logs(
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
      CREATE TABLE weather_cache(
        id INTEGER PRIMARY KEY,
        temperature REAL,
        humidity REAL,
        timestamp INTEGER
      )
    ''');
  }

  // Create
  Future<int> insertScan(ScanModel scan) async {
    Database db = await database;
    int id = await db.insert('scans', scan.toMap());
    _changeController.add(null);
    return id;
  }

  // Read All
  Future<List<ScanModel>> getScans() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scans',
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) {
      return ScanModel.fromMap(maps[i]);
    });
  }

  // Update
  Future<int> updateScan(ScanModel scan) async {
    Database db = await database;
    int rows = await db.update(
      'scans',
      scan.toMap(),
      where: 'id = ?',
      whereArgs: [scan.id],
    );
    _changeController.add(null);
    return rows;
  }

  // Delete
  Future<int> deleteScan(int id) async {
    Database db = await database;
    int rows = await db.delete('scans', where: 'id = ?', whereArgs: [id]);
    _changeController.add(null);
    return rows;
  }

  // Delete All
  Future<int> deleteAllScans() async {
    Database db = await database;
    int rows = await db.delete('scans');
    _changeController.add(null);
    return rows;
  }

  // --- Season Methods ---

  Future<int> insertSeason(SeasonModel season) async {
    Database db = await database;
    // Deactivate other seasons if this one is active
    if (season.isActive) {
      await db.update(
        'durian_seasons',
        {'is_active': 0},
        where: 'is_active = ?',
        whereArgs: [1],
      );
    }
    int id = await db.insert('durian_seasons', season.toMap());
    _changeController.add(null);
    return id;
  }

  Future<SeasonModel?> getCurrentSeason() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'durian_seasons',
      where: 'is_active = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return SeasonModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateSeason(SeasonModel season) async {
    Database db = await database;
    // Deactivate other seasons if this one is set to active
    if (season.isActive) {
      await db.update(
        'durian_seasons',
        {'is_active': 0},
        where: 'id != ?',
        whereArgs: [season.id],
      );
    }
    int rows = await db.update(
      'durian_seasons',
      season.toMap(),
      where: 'id = ?',
      whereArgs: [season.id],
    );
    _changeController.add(null);
    return rows;
  }

  // --- Activity Log Methods ---

  Future<int> insertActivity(ActivityModel activity) async {
    Database db = await database;
    int id = await db.insert('activity_logs', activity.toMap());
    _changeController.add(null);
    return id;
  }

  Future<List<ActivityModel>> getActivities() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'activity_logs',
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) {
      return ActivityModel.fromMap(maps[i]);
    });
  }

  // --- Weather Cache Methods ---

  Future<void> cacheWeather(WeatherModel weather) async {
    Database db = await database;
    // Always replace the row with id=0 (Single Source of Truth)
    await db.insert(
      'weather_cache',
      weather.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<WeatherModel?> getCachedWeather() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'weather_cache',
      where: 'id = ?',
      whereArgs: [0],
    );
    if (maps.isNotEmpty) {
      return WeatherModel.fromMap(maps.first);
    }
    return null;
  }

  void dispose() {
    _changeController.close();
  }
}
