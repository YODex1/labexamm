import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show databaseFactorySqflitePlugin;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/constants/app_constants.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;
  bool _desktopInitialized = false;

  Future<Database> get database async {
    final Database? existing = _database;
    if (existing != null && existing.isOpen) return existing;

    if (!_desktopInitialized) {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.windows ||
              defaultTargetPlatform == TargetPlatform.linux ||
              defaultTargetPlatform == TargetPlatform.macOS)) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      } else if (!kIsWeb) {
        databaseFactory = databaseFactorySqflitePlugin;
      }
      _desktopInitialized = true;
    }

    final String databasesPath = await databaseFactory.getDatabasesPath();
    final String path = p.join(databasesPath, AppConstants.databaseName);

    _database = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: AppConstants.databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        due_at INTEGER,
        reminder_at INTEGER,
        is_completed INTEGER NOT NULL DEFAULT 0,
        completed_at INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_tasks_due_at ON tasks(due_at)',
    );
    await db.execute(
      'CREATE INDEX idx_tasks_completed ON tasks(is_completed)',
    );
    await db.execute(
      'CREATE INDEX idx_tasks_category ON tasks(category)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Schema migrations are applied here as the app evolves.
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
