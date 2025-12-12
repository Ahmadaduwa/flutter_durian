import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/scan_model.dart';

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
    return await openDatabase(path, version: 1, onCreate: _onCreate);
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

  void dispose() {
    _changeController.close();
  }
}
