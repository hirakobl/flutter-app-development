import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/calculation_storage.dart';
import 'cubit/main_screen_cubit.dart';
import 'main_screen.dart';

class MainScreenProvider extends StatelessWidget {
  const MainScreenProvider({super.key, this.storage});

  final CalculationStorage? storage;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<CalculationStorage>(
      create: (_) => storage ?? LocalCalculationStorage(),
      child: BlocProvider(
        create: (context) =>
            MainScreenCubit(context.read<CalculationStorage>()),
        child: const MainScreen(),
      ),
    );
  }
}
