import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/calculation.dart';
import '../../storage/calculation_storage.dart';
import 'main_screen_state.dart';

class MainScreenCubit extends Cubit<MainScreenState> {
  MainScreenCubit(this._storage) : super(const Editing());

  final CalculationStorage _storage;

  Future<void> calculate({
    required double initialSpeed,
    required double finalSpeed,
    required double time,
  }) async {
    if (state case Editing(saving: false)) {
      emit(const Editing(saving: true));
    } else {
      return;
    }

    final change = finalSpeed - initialSpeed;
    // Dividing first avoids overflow for large velocities of opposite signs.
    final acceleration = change.isFinite
        ? change / time
        : finalSpeed / time - initialSpeed / time;
    final calculation = Calculation(
      initialSpeed: initialSpeed,
      finalSpeed: finalSpeed,
      time: time,
      acceleration: acceleration.isFinite ? acceleration : null,
    );

    try {
      await _saveCalculation(calculation);
    } catch (error, stackTrace) {
      if (!isClosed) {
        addError(error, stackTrace);
        emit(const Editing(saveFailed: true));
      }
      return;
    }

    if (!isClosed) emit(CalculationResult(calculation));
  }

  Future<void> _saveCalculation(Calculation calculation) async {
    await _storage.save(calculation);
    try {
      await _storage.rememberInputs(calculation);
    } catch (error, stackTrace) {
      if (!isClosed) addError(error, stackTrace);
    }
  }

  void edit() => emit(const Editing());
}
