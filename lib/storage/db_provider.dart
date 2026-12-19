import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/calculation.dart';

class DBProvider {
  DBProvider._();

  static final instance = DBProvider._();

  Future<Database>? _openingDatabase;

  Future<Database> get _database async {
    final opening = _openingDatabase ??= _initDB();
    try {
      return await opening;
    } catch (_) {
      if (identical(_openingDatabase, opening)) _openingDatabase = null;
      rethrow;
    }
  }

  Future<Database> _initDB() async {
    final factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;
    const name = 'acceleration_lab5.db';
    final path = kIsWeb ? name : '${await factory.getDatabasesPath()}/$name';
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(version: 1, onCreate: _createDB),
    );
  }

  Future<void> _createDB(Database db, int _) => db.execute('''
    CREATE TABLE calculations (
      id INTEGER PRIMARY KEY,
      initial_speed REAL NOT NULL,
      final_speed REAL NOT NULL,
      time REAL NOT NULL,
      acceleration REAL
    )
  ''');

  Future<void> save(Calculation calculation) async {
    final db = await _database;
    await db.insert('calculations', {
      'initial_speed': calculation.initialSpeed,
      'final_speed': calculation.finalSpeed,
      'time': calculation.time,
      'acceleration': calculation.acceleration,
    });
  }

  Future<List<Calculation>> history() async {
    final db = await _database;
    final rows = await db.query('calculations', orderBy: 'id DESC');
    return [
      for (final row in rows)
        Calculation(
          initialSpeed: (row['initial_speed'] as num).toDouble(),
          finalSpeed: (row['final_speed'] as num).toDouble(),
          time: (row['time'] as num).toDouble(),
          acceleration: (row['acceleration'] as num?)?.toDouble(),
        ),
    ];
  }
}
