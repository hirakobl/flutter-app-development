sealed class MainScreenState {
  const MainScreenState();
}

final class Editing extends MainScreenState {
  const Editing();
}

final class CalculationResult extends MainScreenState {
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
