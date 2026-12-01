import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_history.dart';
import 'package:tafortin/features/diet/domain/usecases/get_nutrition_history_usecase.dart';
import 'package:tafortin/features/diet/presentation/cubits/nutrition_history_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/nutrition_history_state.dart';

class _MockGetHistory extends Mock implements GetNutritionHistoryUseCase {}

final _now = DateTime(2026, 11, 30, 15);

NutritionHistory _history(int days) => NutritionHistory(
  from: DateTime(2026, 11, 31 - days),
  to: DateTime(2026, 11, 30),
  loggedDays: days,
);

void main() {
  late _MockGetHistory getHistory;

  setUpAll(() => registerFallbackValue(DateTime(2000)));

  setUp(() {
    getHistory = _MockGetHistory();
    when(
      () => getHistory(
        until: any(named: 'until'),
        days: any(named: 'days'),
      ),
    ).thenAnswer((invocation) async => _history(invocation.namedArguments[#days] as int));
  });

  test('carrega a última semana', () async {
    final cubit = NutritionHistoryCubit(getHistory, now: () => _now);
    await cubit.load();

    expect(cubit.state.status, NutritionHistoryStatus.success);
    expect(cubit.state.history, _history(7));
    verify(() => getHistory(until: _now, days: 7)).called(1);
  });

  test('troca de período e ignora a resposta do período antigo', () async {
    final slowWeek = Completer<NutritionHistory>();
    when(() => getHistory(until: any(named: 'until'), days: 7)).thenAnswer((_) => slowWeek.future);

    final cubit = NutritionHistoryCubit(getHistory, now: () => _now);
    final firstLoad = cubit.load();

    cubit.rangeChanged(HistoryRange.month);
    await pumpEventQueue();
    slowWeek.complete(_history(7));
    await firstLoad;

    expect(cubit.state.range, HistoryRange.month);
    expect(cubit.state.history, _history(30));
  });

  test('mostra a falha', () async {
    when(
      () => getHistory(
        until: any(named: 'until'),
        days: any(named: 'days'),
      ),
    ).thenThrow(const NetworkException('Sem conexão.'));

    final cubit = NutritionHistoryCubit(getHistory, now: () => _now);
    await cubit.load();

    expect(cubit.state.status, NutritionHistoryStatus.failure);
    expect(cubit.state.errorMessage, 'Sem conexão.');
  });
}
