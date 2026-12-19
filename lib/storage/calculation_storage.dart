import '../models/calculation.dart';
import 'db_provider.dart';
import 'preferences_storage.dart';

abstract interface class CalculationStorage {
  Future<void> save(Calculation calculation);
  Future<List<Calculation>> history();
  Future<void> rememberInputs(Calculation calculation);
  Future<List<String>?> lastInputs();
}

class LocalCalculationStorage implements CalculationStorage {
  final _database = DBProvider.instance;
  final _preferences = PreferencesStorage();

  @override
  Future<void> save(Calculation calculation) => _database.save(calculation);

  @override
  Future<List<Calculation>> history() => _database.history();

  @override
  Future<void> rememberInputs(Calculation calculation) =>
      _preferences.rememberInputs(calculation);

  @override
  Future<List<String>?> lastInputs() => _preferences.lastInputs();
}
