import 'package:flutter_bloc/flutter_bloc.dart';

import 'calculation_storage.dart';

sealed class AccelerationState {
  const AccelerationState();
}

final class Editing extends AccelerationState {
  const Editing({this.saving = false, this.saveFailed = false});

  final bool saving;
  final bool saveFailed;
}

final class CalculationResult extends AccelerationState {
  const CalculationResult(this.calculation);

  final Calculation calculation;
}

class AccelerationCubit extends Cubit<AccelerationState> {
  AccelerationCubit(this._storage) : super(const Editing());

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
      await _storage.save(calculation);
    } catch (error, stackTrace) {
      if (!isClosed) {
        addError(error, stackTrace);
        emit(const Editing(saveFailed: true));
      }
      return;
    }

    try {
      await _storage.rememberInputs(calculation);
    } catch (error, stackTrace) {
      if (!isClosed) addError(error, stackTrace);
    }
    if (!isClosed) emit(CalculationResult(calculation));
  }

  void edit() => emit(const Editing());
}
