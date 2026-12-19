import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/calculation_storage.dart';
import 'cubit/history_screen_cubit.dart';
import 'history_screen.dart';

class HistoryScreenProvider extends StatelessWidget {
  const HistoryScreenProvider({super.key, required this.storage});

  final CalculationStorage storage;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryScreenCubit(storage)..load(),
      child: const HistoryScreen(),
    );
  }
}
