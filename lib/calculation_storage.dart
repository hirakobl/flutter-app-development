import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class Calculation {
  const Calculation({
    required this.initialSpeed,
    required this.finalSpeed,
    required this.time,
    required this.acceleration,
  });

  final double initialSpeed;
  final double finalSpeed;
  final double time;
  final double? acceleration;
}

abstract interface class CalculationStorage {
  Future<void> save(Calculation calculation);
  Future<List<Calculation>> history();
  Future<void> rememberInputs(Calculation calculation);
  Future<List<String>?> lastInputs();
}

class LocalCalculationStorage implements CalculationStorage {
  static const _lastInputsKey = 'lab5.lastInputs';
  final _preferences = SharedPreferencesAsync();
  Future<Database>? _openingDatabase;

  Future<Database> _database() async {
    try {
      return await (_openingDatabase ??= _open());
    } catch (_) {
      _openingDatabase = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;
    const name = 'acceleration_lab5.db';
    final path = kIsWeb ? name : '${await factory.getDatabasesPath()}/$name';
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE calculations (
            id INTEGER PRIMARY KEY,
            initial_speed REAL NOT NULL,
            final_speed REAL NOT NULL,
            time REAL NOT NULL,
            acceleration REAL
          )
        '''),
      ),
    );
  }

  @override
  Future<void> save(Calculation calculation) async {
    final db = await _database();
    await db.insert('calculations', {
      'initial_speed': calculation.initialSpeed,
      'final_speed': calculation.finalSpeed,
      'time': calculation.time,
      'acceleration': calculation.acceleration,
    });
  }

  @override
  Future<List<Calculation>> history() async {
    final db = await _database();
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

  @override
  Future<void> rememberInputs(Calculation calculation) =>
      _preferences.setStringList(_lastInputsKey, [
        calculation.initialSpeed.toString(),
        calculation.finalSpeed.toString(),
        calculation.time.toString(),
      ]);

  @override
  Future<List<String>?> lastInputs() async {
    final values = await _preferences.getStringList(_lastInputsKey);
    return values?.length == 3 ? values : null;
  }
}
