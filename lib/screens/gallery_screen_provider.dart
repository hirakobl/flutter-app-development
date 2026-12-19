import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../requests/api.dart';
import 'cubit/gallery_cubit.dart';
import 'gallery_screen.dart';

class GalleryScreenProvider extends StatelessWidget {
  const GalleryScreenProvider({super.key, this.client});

  final http.Client? client;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<http.Client>(
      create: (_) => client ?? http.Client(),
      dispose: (client) => client.close(),
      child: BlocProvider(
        create: (context) =>
            GalleryCubit(CatApi(context.read<http.Client>()))..load(),
        child: const GalleryScreen(),
      ),
    );
  }
}
