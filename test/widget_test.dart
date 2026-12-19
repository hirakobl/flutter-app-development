import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/main.dart';
import 'package:my_app/models/calculation.dart';
import 'package:my_app/storage/calculation_storage.dart';

class _MemoryStorage implements CalculationStorage {
  final _entries = <Calculation>[];

  @override
  Future<void> save(Calculation calculation) async => _entries.add(calculation);

  @override
  Future<List<Calculation>> history() async => _entries.reversed.toList();

  @override
  Future<void> rememberInputs(Calculation calculation) async {}

  @override
  Future<List<String>?> lastInputs() async => null;
}

Future<void> _fillInput(
  WidgetTester tester, {
  required String initialSpeed,
  required String finalSpeed,
  required String time,
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), initialSpeed);
  await tester.enterText(fields.at(1), finalSpeed);
  await tester.enterText(fields.at(2), time);
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  final button = find.text('Рассчитать');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Validates the fields and consent before calculating', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(storage: _MemoryStorage()));
    expect(find.text('Шагдаров Галсан Батоевич'), findsOneWidget);

    await _submit(tester);
    expect(find.text('Заполните поле'), findsNWidgets(3));
    expect(find.text('Подтвердите согласие'), findsOneWidget);
    expect(find.text('Результат расчёта'), findsNothing);

    await _fillInput(tester, initialSpeed: '5', finalSpeed: '17', time: '3');
    await _submit(tester);
    expect(find.text('Подтвердите согласие'), findsOneWidget);
    expect(find.text('Результат расчёта'), findsNothing);

    await _fillInput(tester, initialSpeed: 'NaN', finalSpeed: '17', time: '0');
    final consent = find.byType(CheckboxListTile);
    await tester.ensureVisible(consent);
    await tester.tap(consent);
    await _submit(tester);

    expect(find.text('Введите число'), findsOneWidget);
    expect(find.text('Время должно быть больше нуля'), findsOneWidget);
    expect(find.text('Результат расчёта'), findsNothing);
  });

  testWidgets('Shows the result and returns to the filled form', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MyApp(storage: _MemoryStorage()));

    await _fillInput(tester, initialSpeed: '5', finalSpeed: '17', time: '3');
    final consent = find.byType(CheckboxListTile);
    await tester.ensureVisible(consent);
    await tester.tap(consent);
    await _submit(tester);

    expect(find.text('Результат расчёта'), findsOneWidget);
    final resultContext = tester.element(find.text('Результат расчёта'));
    expect(Navigator.of(resultContext).canPop(), isFalse);
    expect(find.text('4 м/с²'), findsOneWidget);
    expect(find.text('5 м/с'), findsOneWidget);
    expect(find.text('17 м/с'), findsOneWidget);
    expect(find.text('3 с'), findsOneWidget);

    await tester.tap(find.text('Вернуться к форме'));
    await tester.pumpAndSettle();

    expect(find.text('Расчёт ускорения'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(consent).value, isTrue);

    await tester.tap(find.byTooltip('История расчётов'));
    await tester.pumpAndSettle();
    expect(find.text('История расчётов'), findsOneWidget);
    expect(find.text('4 м/с²'), findsOneWidget);
    expect(find.textContaining('Конечная скорость: 17 м/с'), findsOneWidget);
  });

  testWidgets('Accepts signed speeds and a decimal comma', (tester) async {
    await tester.pumpWidget(MyApp(storage: _MemoryStorage()));
    await _fillInput(
      tester,
      initialSpeed: '2,5',
      finalSpeed: '-1,5',
      time: '2,5',
    );
    await tester.tap(find.byType(CheckboxListTile));
    await _submit(tester);

    expect(find.text('-1,6 м/с²'), findsOneWidget);
  });
}
