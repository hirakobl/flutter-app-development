import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'cat_api.dart';
import 'gallery_cubit.dart';
import 'gallery_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.client});

  final http.Client? client;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF705446),
      surface: const Color(0xFFFDF8F2),
    );

    return MaterialApp(
      title: 'Котогалерея',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: colors.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
        ),
      ),
      home: RepositoryProvider<http.Client>(
        create: (_) => client ?? http.Client(),
        dispose: (client) => client.close(),
        child: BlocProvider(
          create: (context) =>
              GalleryCubit(CatApi(context.read<http.Client>()))..load(),
          child: const GalleryPage(),
        ),
      ),
    );
  }
}
