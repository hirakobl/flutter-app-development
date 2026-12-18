import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'calculation_storage.dart';
import 'number_format.dart';

sealed class HistoryState {
  const HistoryState();
}

final class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

final class HistoryLoaded extends HistoryState {
  const HistoryLoaded(this.calculations);

  final List<Calculation> calculations;
}

final class HistoryError extends HistoryState {
  const HistoryError();
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._storage) : super(const HistoryLoading());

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

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('История расчётов')),
      body: SafeArea(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) => switch (state) {
            HistoryLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            HistoryError() => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Не удалось загрузить историю'),
                  TextButton(
                    onPressed: context.read<HistoryCubit>().load,
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
            HistoryLoaded(:final calculations) when calculations.isEmpty =>
              const Center(child: Text('Расчётов пока нет')),
            HistoryLoaded(:final calculations) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: calculations.length,
                  itemBuilder: (context, index) {
                    final item = calculations[index];
                    final acceleration = item.acceleration;
                    return Card(
                      child: ListTile(
                        title: Text(
                          acceleration == null
                              ? 'Результат вне допустимого диапазона'
                              : '${formatNumber(acceleration)} м/с²',
                        ),
                        subtitle: Text(
                          'Начальная скорость: ${formatNumber(item.initialSpeed)} м/с\n'
                          'Конечная скорость: ${formatNumber(item.finalSpeed)} м/с\n'
                          'Время: ${formatNumber(item.time)} с',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}
