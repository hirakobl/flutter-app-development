import '../../models/calculation.dart';

sealed class MainScreenState {
  const MainScreenState();
}

final class Editing extends MainScreenState {
  const Editing({this.saving = false, this.saveFailed = false});

  final bool saving;
  final bool saveFailed;
}

final class CalculationResult extends MainScreenState {
  const CalculationResult(this.calculation);

  final Calculation calculation;
}
