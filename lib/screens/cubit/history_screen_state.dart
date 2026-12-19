import '../../models/calculation.dart';

sealed class HistoryScreenState {
  const HistoryScreenState();
}

final class HistoryLoading extends HistoryScreenState {
  const HistoryLoading();
}

final class HistoryLoaded extends HistoryScreenState {
  const HistoryLoaded(this.calculations);

  final List<Calculation> calculations;
}

final class HistoryError extends HistoryScreenState {
  const HistoryError();
}
