import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/journal.dart';
import 'package:my_app/main.dart';
import 'package:my_app/weather_api.dart';

void main() {
  test(
    'Interpretation includes boundaries and rejects out-of-range values',
    () {
      for (final p in [0, 29]) {
        expect(interpretChance(p), 'Низкая вероятность');
      }
      for (final p in [30, 69]) {
        expect(interpretChance(p), 'Средняя вероятность');
      }
      for (final p in [70, 100]) {
        expect(interpretChance(p), 'Высокая вероятность');
      }
      expect(() => interpretChance(101), throwsRangeError);
      expect(() => interpretChance(-1), throwsRangeError);
    },
  );

  test('Selects the upcoming hourly forecast across midnight', () {
    final report = WeatherApi.parse(City.moscow, {
      'current': {
        'time': '2026-12-18T23:45',
        'temperature_2m': -3.5,
        'relative_humidity_2m': 80,
      },
      'hourly': {
        'time': ['2026-12-18T23:00', '2026-12-19T00:00'],
        'precipitation_probability': [12, 75],
      },
    });
    expect(report.chance, 75);
    expect(report.forecastHour, '2026-12-19T00:00');
    expect(WeatherReport.fromJson(report.toJson()).temperature, -3.5);
  });

  testWidgets('Rejects an invalid percentage on the calculation page', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _TestPage()));
    await tester.enterText(find.byType(TextField), '101');
    await tester.tap(find.text('Оценить'));
    await tester.pump();
    expect(find.text('Введите целое число от 0 до 100'), findsOneWidget);
  });
}

class _TestJournalStore extends Fake implements JournalStore {}

class _TestPage extends StatelessWidget {
  const _TestPage();
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => WeatherCubit(
      WeatherApi(),
      _TestJournalStore(),
      const WeatherJournal([], []),
    ),
    child: const RainPage(),
  );
}
