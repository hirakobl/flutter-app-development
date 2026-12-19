import 'package:flutter_bloc/flutter_bloc.dart';

import 'main_screen_state.dart';

class MainScreenCubit extends Cubit<MainScreenState> {
  MainScreenCubit() : super(const Editing());

  void calculate({
    required double initialSpeed,
    required double finalSpeed,
    required double time,
  }) {
    final change = finalSpeed - initialSpeed;
    // Dividing first avoids overflow for large velocities of opposite signs.
    final acceleration = change.isFinite
        ? change / time
        : finalSpeed / time - initialSpeed / time;
    emit(
      CalculationResult(
        initialSpeed: initialSpeed,
        finalSpeed: finalSpeed,
        time: time,
        acceleration: acceleration,
      ),
    );
  }

  void edit() => emit(const Editing());
}
