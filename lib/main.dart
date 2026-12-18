import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'acceleration_cubit.dart';
import 'calculation_storage.dart';
import 'history_page.dart';
import 'number_format.dart';

const studentName = 'Шагдаров Галсан Батоевич';
const _studentTitle = FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(studentName),
);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.storage});

  final CalculationStorage? storage;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(seedColor: const Color(0xFF16685E));

    return MaterialApp(
      title: 'Расчёт ускорения',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xFFF0F6F4),
        appBarTheme: AppBarTheme(
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colors.surfaceContainerLowest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: RepositoryProvider<CalculationStorage>(
        create: (_) => storage ?? LocalCalculationStorage(),
        child: BlocProvider(
          create: (context) =>
              AccelerationCubit(context.read<CalculationStorage>()),
          child: const CalculatorPage(),
        ),
      ),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  bool _consent = false;
  final _formKey = GlobalKey<FormState>();
  final _initialSpeed = TextEditingController();
  final _finalSpeed = TextEditingController();
  final _time = TextEditingController();

  @override
  void initState() {
    super.initState();
    _restoreInputs();
  }

  Future<void> _restoreInputs() async {
    try {
      final saved = await context.read<CalculationStorage>().lastInputs();
      if (!mounted ||
          saved == null ||
          _initialSpeed.text.isNotEmpty ||
          _finalSpeed.text.isNotEmpty ||
          _time.text.isNotEmpty) {
        return;
      }
      _initialSpeed.text = saved[0];
      _finalSpeed.text = saved[1];
      _time.text = saved[2];
    } catch (error) {
      debugPrint('Could not restore saved inputs: $error');
    }
  }

  void _openHistory() {
    final storage = context.read<CalculationStorage>();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => HistoryCubit(storage)..load(),
          child: const HistoryPage(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _initialSpeed.dispose();
    _finalSpeed.dispose();
    _time.dispose();
    super.dispose();
  }

  double? _parseNumber(String? text) {
    final value = double.tryParse((text ?? '').trim().replaceAll(',', '.'));
    return value != null && value.isFinite ? value : null;
  }

  String? _validateNumber(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Заполните поле';
    }
    return _parseNumber(text) == null ? 'Введите число' : null;
  }

  String? _validateTime(String? text) {
    final numberError = _validateNumber(text);
    if (numberError != null) {
      return numberError;
    }

    return _parseNumber(text)! <= 0 ? 'Время должно быть больше нуля' : null;
  }

  void _showResult() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<AccelerationCubit>().calculate(
      initialSpeed: _parseNumber(_initialSpeed.text)!,
      finalSpeed: _parseNumber(_finalSpeed.text)!,
      time: _parseNumber(_time.text)!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccelerationCubit, AccelerationState>(
      builder: (context, state) => switch (state) {
        Editing() => _buildForm(context, state),
        CalculationResult(:final calculation) => _ResultView(
          input: calculation,
        ),
      },
    );
  }

  Widget _buildForm(BuildContext context, Editing state) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const speedKeyboard = TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    );

    return Scaffold(
      appBar: AppBar(
        title: _studentTitle,
        leading: IconButton(
          onPressed: state.saving ? null : _openHistory,
          icon: const Icon(Icons.history),
          tooltip: 'История расчётов',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Лабораторная работа № 5 · Вариант 9',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Расчёт ускорения',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Равноускоренное движение',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    color: colors.surface,
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: colors.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _initialSpeed,
                              decoration: const InputDecoration(
                                labelText: 'Начальная скорость, м/с',
                              ),
                              keyboardType: speedKeyboard,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateNumber,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _finalSpeed,
                              decoration: const InputDecoration(
                                labelText: 'Конечная скорость, м/с',
                              ),
                              keyboardType: speedKeyboard,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateNumber,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _time,
                              decoration: const InputDecoration(
                                labelText: 'Время, с',
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.done,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateTime,
                            ),
                            const SizedBox(height: 8),
                            FormField<bool>(
                              initialValue: _consent,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (value) =>
                                  value == true ? null : 'Подтвердите согласие',
                              builder: (field) => CheckboxListTile(
                                value: field.value,
                                onChanged: (value) {
                                  _consent = value ?? false;
                                  field.didChange(_consent);
                                },
                                isError: field.hasError,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                                title: const Text(
                                  'Согласен на обработку данных',
                                ),
                                subtitle: field.hasError
                                    ? Text(
                                        field.errorText!,
                                        style: TextStyle(color: colors.error),
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (state.saveFailed)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  'Не удалось сохранить расчёт. Попробуйте ещё раз.',
                                  style: TextStyle(color: colors.error),
                                ),
                              ),
                            FilledButton(
                              onPressed: state.saving ? null : _showResult,
                              child: Text(
                                state.saving ? 'Сохраняем…' : 'Рассчитать',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.input});

  final Calculation input;

  Widget _measurement(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final acceleration = input.acceleration;
    final hasResult = acceleration != null;

    return Scaffold(
      appBar: AppBar(title: _studentTitle),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Результат расчёта',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: hasResult
                          ? colors.primaryContainer
                          : colors.errorContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ускорение', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                            hasResult
                                ? '${formatNumber(acceleration)} м/с²'
                                : 'Результат вне допустимого диапазона',
                            style: hasResult
                                ? theme.textTheme.displaySmall?.copyWith(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  )
                                : theme.textTheme.titleLarge?.copyWith(
                                    color: colors.onErrorContainer,
                                  ),
                          ),
                          const SizedBox(height: 8),
                          const Text('a = (v − v₀) / t'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _measurement(
                    'Начальная скорость',
                    '${formatNumber(input.initialSpeed)} м/с',
                  ),
                  _measurement(
                    'Конечная скорость',
                    '${formatNumber(input.finalSpeed)} м/с',
                  ),
                  _measurement('Время', '${formatNumber(input.time)} с'),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => context.read<AccelerationCubit>().edit(),
                    child: const Text('Вернуться к форме'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
