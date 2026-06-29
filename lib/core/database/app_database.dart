// ============================================================
// Application Database
// ------------------------------------------------------------
// This class manages the SQLite database used inside the
// ParkLift Smart Parking Elevator System.
//
// Features:
// - Initializes SQLite database
// - Creates required application tables
// - Provides singleton database access
// - Stores user authentication data
// - Stores simulation history records
//
// Technologies Used:
// - SQLite Database
// - sqflite Package
// - Singleton Database Pattern
// ============================================================

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Main SQLite database manager.
class AppDatabase {

  // Singleton database instance.
  static final AppDatabase instance =
  AppDatabase._init();

  // Internal database object.
  static Database? _database;

  // Private constructor for singleton pattern.
  AppDatabase._init();

  // Returns initialized database instance.
  Future<Database> get database async {

    // Return existing database if already initialized.
    if (_database != null) return _database!;

    // Initialize database if not created yet.
    _database = await _initDB('parklift.db');

    return _database!;
  }

  // Initializes SQLite database connection.
  Future<Database> _initDB(
      String filePath,
      ) async {

    // Get local database directory path.
    final dbPath =
    await getDatabasesPath();

    // Generate full database path.
    final path = join(dbPath, filePath);

    // Open or create database.
    return await openDatabase(
      path,

      version: 1,

      // Create tables during first launch.
      onCreate: _createDB,
    );
  }

  // Creates required application tables.
  Future<void> _createDB(
      Database db,
      int version,
      ) async {
// rabii@gmail.com rabii2026  u can use the for testing the auth part abd the whole app? system
    // ============================================================
    // Users Table
    // Stores authentication and user information.
    // ============================================================

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // ============================================================
    // Simulation History Table
    // Stores elevator movement and activity records.
    // ============================================================

    await db.execute('''
  CREATE TABLE simulation_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    floor INTEGER NOT NULL,
    direction TEXT NOT NULL,
    status TEXT NOT NULL,
    created_at TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id)
  )
''');
  }

  // Closes database connection safely.
  Future close() async {

    // Get active database instance.
    final db = await instance.database;

    // Close SQLite connection.
    db.close();
  }
}