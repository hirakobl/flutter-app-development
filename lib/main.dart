import 'package:material_ui/material_ui.dart';

const studentName = 'Шагдаров Галсан Батоевич';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Компоновка виджетов',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9FBAFF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121621),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E2433),
          foregroundColor: Color(0xFFF4F6FC),
        ),
      ),
      home: const LayoutPage(),
    );
  }
}

class LayoutPage extends StatelessWidget {
  const LayoutPage({super.key});

  static const _tiles = [
    (icon: Icons.star_rounded, label: 'Звезда', color: Color(0xFFFFD98E)),
    (icon: Icons.favorite_rounded, label: 'Сердце', color: Color(0xFFFFB7CB)),
    (icon: Icons.eco_rounded, label: 'Лист', color: Color(0xFFB7E2B0)),
    (icon: Icons.water_drop_rounded, label: 'Капля', color: Color(0xFF9FE3EF)),
    (icon: Icons.bolt_rounded, label: 'Молния', color: Color(0xFFC6BEFF)),
    (icon: Icons.music_note_rounded, label: 'Нота', color: Color(0xFFFFC5A6)),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(fit: BoxFit.scaleDown, child: Text(studentName)),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Лабораторная работа № 2 · Вариант 9',
                    textAlign: TextAlign.center,
                    style: textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Компоновка виджетов',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      for (final tile in _tiles)
                        Container(
                          width: 100,
                          height: 100,
                          margin: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: tile.color,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            tile.icon,
                            size: 38,
                            color: const Color(0xFF1E2433),
                            semanticLabel: tile.label,
                          ),
                        ),
                    ],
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
