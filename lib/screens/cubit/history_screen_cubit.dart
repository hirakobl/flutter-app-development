import 'package:flutter_bloc/flutter_bloc.dart';

import '../../storage/calculation_storage.dart';
import 'history_screen_state.dart';

class HistoryScreenCubit extends Cubit<HistoryScreenState> {
  HistoryScreenCubit(this._storage) : super(const HistoryLoading());

  final CalculationStorage _storage;

  Future<void> load() async {
    emit(const HistoryLoading());
    try {
      final calculations = await _storage.history();
      if (!isClosed) emit(HistoryLoaded(calculations));
    } catch (error, stackTrace) {
      if (!isClosed) {
        addError(error, stackTrace);
        emit(const HistoryError());
      }
    }
  }
}
