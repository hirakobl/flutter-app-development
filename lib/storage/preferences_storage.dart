import 'package:shared_preferences/shared_preferences.dart';

import '../models/calculation.dart';

class PreferencesStorage {
  static const _lastInputsKey = 'lab5.lastInputs';

  final _preferences = SharedPreferencesAsync();

  Future<void> rememberInputs(Calculation calculation) =>
      _preferences.setStringList(_lastInputsKey, [
        calculation.initialSpeed.toString(),
        calculation.finalSpeed.toString(),
        calculation.time.toString(),
      ]);

  Future<List<String>?> lastInputs() async {
    final values = await _preferences.getStringList(_lastInputsKey);
    return values?.length == 3 ? values : null;
  }
}
