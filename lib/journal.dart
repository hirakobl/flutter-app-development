import 'dart:convert';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'weather_api.dart';

String interpretChance(int percent) {
  RangeError.checkValueInInterval(percent, 0, 100, 'percent');
  if (percent < 30) return 'Низкая вероятность';
  if (percent < 70) return 'Средняя вероятность';
  return 'Высокая вероятность';
}

class RainCheck {
  const RainCheck(this.percent, this.at);
  final int percent;
  final DateTime at;
}

class WeatherJournal {
  const WeatherJournal(this.reports, this.checks);
  final List<WeatherReport> reports;
  final List<RainCheck> checks;
}

class JournalStore {
  final _preferences = SharedPreferencesAsync();
  final _random = Random();

  Future<void> append(String kind, Map<String, Object> record) {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final key = 'lab7.$timestamp.${_random.nextInt(1 << 30)}.$kind';
    return _preferences.setString(key, jsonEncode(record));
  }

  Future<WeatherJournal> read() async {
    final keys =
        (await _preferences.getKeys())
            .where((key) => key.startsWith('lab7.'))
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final entries = await _preferences.getAll(allowList: keys.toSet());
    final reports = <WeatherReport>[];
    final checks = <RainCheck>[];
    for (final key in keys) {
      final raw = entries[key];
      if (raw is! String) continue;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (key.endsWith('.weather')) {
        reports.add(WeatherReport.fromJson(data));
      } else if (key.endsWith('.check')) {
        checks.add(
          RainCheck(
            data['percent'] as int,
            DateTime.parse(data['at'] as String),
          ),
        );
      }
    }
    return WeatherJournal(reports, checks);
  }
}

class WeatherCubit extends Cubit<WeatherJournal> {
  WeatherCubit(this.api, this.store, WeatherJournal initial) : super(initial);
  final WeatherApi api;
  final JournalStore store;

  Future<void> request(City city) async {
    final report = await api.fetch(city);
    await store.append('weather', report.toJson());
    if (!isClosed) {
      emit(WeatherJournal([report, ...state.reports], state.checks));
    }
  }

  Future<void> evaluate(int percent) async {
    RangeError.checkValueInInterval(percent, 0, 100, 'percent');
    final check = RainCheck(percent, DateTime.now());
    await store.append('check', {
      'percent': percent,
      'at': check.at.toIso8601String(),
    });
    if (!isClosed) {
      emit(WeatherJournal(state.reports, [check, ...state.checks]));
    }
  }
}
