import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AccelerationState {
  const AccelerationState();
}

final class Editing extends AccelerationState {
  const Editing();
}

final class CalculationResult extends AccelerationState {
  const CalculationResult({
    required this.initialSpeed,
    required this.finalSpeed,
    required this.time,
    required this.acceleration,
  });

  final double initialSpeed;
  final double finalSpeed;
  final double time;
  final double acceleration;
}

class AccelerationCubit extends Cubit<AccelerationState> {
  AccelerationCubit() : super(const Editing());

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
