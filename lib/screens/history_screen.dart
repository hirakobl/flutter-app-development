import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'cubit/history_screen_cubit.dart';
import 'cubit/history_screen_state.dart';
import 'number_format.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('История расчётов')),
      body: SafeArea(
        child: BlocBuilder<HistoryScreenCubit, HistoryScreenState>(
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
                    onPressed: context.read<HistoryScreenCubit>().load,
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
