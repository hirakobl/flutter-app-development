import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'journal.dart';
import 'weather_api.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});
  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  final store = JournalStore();
  late Future<WeatherJournal> initial = store.read();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Погода и осадки',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff126b78)),
      scaffoldBackgroundColor: const Color(0xfff1f6f7),
    ),
    home: FutureBuilder<WeatherJournal>(
      future: initial,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => setState(() => initial = store.read()),
                child: const Text('Не удалось прочитать историю. Повторить'),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return BlocProvider(
          create: (_) =>
              WeatherCubit(WeatherApi(), store, snapshot.requireData),
          child: const WeatherPage(),
        );
      },
    ),
  );
}

String displayTime(String iso) {
  final time = DateTime.parse(iso);
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.day)}.${two(time.month)}.${time.year} · ${two(time.hour)}:${two(time.minute)}';
}

Future<void> openLink(BuildContext context, Uri uri) async {
  try {
    if (await launchUrl(uri, webOnlyWindowName: '_blank')) return;
  } catch (_) {
    // Surface platform and browser failures in the same way.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Не удалось открыть ссылку')));
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});
  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  late City city =
      context.read<WeatherCubit>().state.reports.firstOrNull?.city ??
      City.values.first;
  bool busy = false;
  String? error;

  Future<void> _request() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.read<WeatherCubit>().request(city);
    } catch (_) {
      error = 'Не удалось получить или сохранить прогноз. Попробуйте ещё раз.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<WeatherCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода и осадки'),
        actions: [
          IconButton(
            tooltip: 'О разработчике',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DeveloperPage()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<WeatherCubit, WeatherJournal>(
        builder: (context, journal) {
          final report = journal.reports
              .where((item) => item.city == city)
              .firstOrNull;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Text(
                    'Лабораторная № 7 · Вариант 9',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<City>(
                    initialValue: city,
                    decoration: const InputDecoration(
                      labelText: 'Город',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final item in City.values)
                        DropdownMenuItem(value: item, child: Text(item.label)),
                    ],
                    onChanged: busy
                        ? null
                        : (next) => setState(() {
                            city = next!;
                            error = null;
                          }),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: busy ? null : _request,
                    icon: const Icon(Icons.cloud_sync_outlined),
                    label: Text(busy ? 'Загрузка…' : 'Запросить погоду'),
                  ),
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  if (report != null)
                    Card(
                      color: theme.colorScheme.primaryContainer,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${report.city.label} · ${displayTime(report.observed)}',
                              style: theme.textTheme.labelLarge,
                            ),
                            Text(
                              '${report.temperature} °C',
                              style: theme.textTheme.displayMedium,
                            ),
                            Text('Влажность ${report.humidity}%'),
                            const Divider(),
                            Text(
                              'Вероятность осадков: ${report.chance}%',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              'Прогноз на ${displayTime(report.forecastHour)}',
                            ),
                            TextButton(
                              onPressed: () => openLink(
                                context,
                                Uri.parse('https://open-meteo.com/'),
                              ),
                              child: const Text('Данные Open-Meteo'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: RainPage(initialPercent: report?.chance),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.percent),
                    label: const Text('Оценить вероятность'),
                  ),
                  TextButton.icon(
                    onPressed: () => openLink(context, city.radar),
                    icon: const Icon(Icons.radar),
                    label: const Text('Открыть радар осадков'),
                  ),
                  const SizedBox(height: 16),
                  Text('История запросов', style: theme.textTheme.titleLarge),
                  if (journal.reports.isEmpty) const Text('Запросов пока нет'),
                  for (final entry in journal.reports)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(entry.city.label),
                      subtitle: Text(displayTime(entry.observed)),
                      trailing: Text(
                        '${entry.temperature} °C · ${entry.chance}%',
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class RainPage extends StatefulWidget {
  const RainPage({super.key, this.initialPercent});
  final int? initialPercent;
  @override
  State<RainPage> createState() => _RainPageState();
}

class _RainPageState extends State<RainPage> {
  late final input = TextEditingController(
    text: widget.initialPercent?.toString(),
  );
  String? error;
  int? result;
  bool saving = false;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> _evaluate() async {
    if (saving) return;
    final percent = int.tryParse(input.text.trim());
    if (percent == null || percent < 0 || percent > 100) {
      setState(() {
        error = 'Введите целое число от 0 до 100';
        result = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      saving = true;
      error = null;
      result = null;
    });
    try {
      await context.read<WeatherCubit>().evaluate(percent);
      if (mounted) setState(() => result = percent);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Не удалось сохранить оценку. Повторите попытку.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Оценка осадков')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Вероятность осадков',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: input,
                  enabled: !saving,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {
                    result = null;
                    error = null;
                  }),
                  decoration: InputDecoration(
                    labelText: 'Вероятность, %',
                    errorText: error,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Учебная шкала: 0–29% — низкая, 30–69% — средняя, 70–100% — высокая.',
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: saving ? null : _evaluate,
                  child: const Text('Оценить'),
                ),
                if (result != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        '$result% · ${interpretChance(result!)}',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Text('История оценок', style: theme.textTheme.titleLarge),
                BlocBuilder<WeatherCubit, WeatherJournal>(
                  builder: (_, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.checks.isEmpty) const Text('Оценок пока нет'),
                      for (final entry in state.checks)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${entry.percent}% · ${interpretChance(entry.percent)}',
                          ),
                          subtitle: Text(
                            displayTime(entry.at.toLocal().toIso8601String()),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DeveloperPage extends StatelessWidget {
  const DeveloperPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О разработчике')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Шагдаров Галсан Батоевич',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text('ИСТУ-23 · Лабораторная работа № 7 · Вариант 9'),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () =>
                openLink(context, Uri.parse('https://github.com/hirakobl')),
            icon: const Icon(Icons.link),
            label: const Text('GitHub · hirakobl'),
          ),
        ],
      ),
    ),
  );
}
