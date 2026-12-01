import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/diet/domain/entities/daily_nutrition.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/usecases/copy_food_logs_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/delete_food_log_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/delete_meal_plan_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/delete_water_log_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/diet_diary_usecases.dart';
import 'package:tafortin/features/diet/domain/usecases/food_search_usecases.dart';
import 'package:tafortin/features/diet/domain/usecases/get_daily_nutrition_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/log_food_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/log_water_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/update_food_log_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/watch_diet_changes_usecase.dart';
import 'package:tafortin/features/diet/presentation/cubits/diet_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/diet_state.dart';

class _MockGetDaily extends Mock implements GetDailyNutritionUseCase {}

class _MockLogFood extends Mock implements LogFoodUseCase {}

class _MockUpdateFoodLog extends Mock implements UpdateFoodLogUseCase {}

class _MockDeleteFoodLog extends Mock implements DeleteFoodLogUseCase {}

class _MockCopyFoodLogs extends Mock implements CopyFoodLogsUseCase {}

class _MockLogWater extends Mock implements LogWaterUseCase {}

class _MockDeleteWaterLog extends Mock implements DeleteWaterLogUseCase {}

class _MockDeleteMealPlan extends Mock implements DeleteMealPlanUseCase {}

class _MockFoodSearch extends Mock implements FoodSearchUseCases {}

class _MockWatchChanges extends Mock implements WatchDietChangesUseCase {}

final _today = DateTime(2026, 11, 30);

const _paoFrances = MealPlanItem(
  id: 1,
  foodId: 8,
  foodName: 'Pão francês',
  quantity: 50,
  nutrients: Nutrients(calories: 150, protein: 4, carbohydrates: 29.3, fat: 1.6),
);

const _breakfast = DailyMeal(mealType: MealType.breakfast, plannedItems: [_paoFrances]);

DailyNutrition _dayOf(DateTime date) => DailyNutrition(
  date: date,
  hasMealPlan: true,
  water: const DailyWater(
    consumed: 500,
    target: 2800,
    logs: [WaterLog(id: 1, amount: 200), WaterLog(id: 2, amount: 300)],
  ),
  meals: const [_breakfast],
);

FoodLog _log({MealType mealType = MealType.breakfast}) => FoodLog(
  id: 7,
  foodId: 8,
  foodName: 'Pão francês',
  mealType: mealType,
  quantity: 50,
  date: _today,
  nutrients: const Nutrients(calories: 150),
);

void main() {
  late _MockGetDaily getDaily;
  late _MockLogFood logFood;
  late _MockUpdateFoodLog updateFoodLog;
  late _MockDeleteFoodLog deleteFoodLog;
  late _MockCopyFoodLogs copyFoodLogs;
  late _MockLogWater logWater;
  late _MockDeleteWaterLog deleteWaterLog;
  late _MockDeleteMealPlan deleteMealPlan;
  late _MockWatchChanges watchChanges;
  late StreamController<void> changes;

  setUpAll(() {
    registerFallbackValue(DateTime(2000));
    registerFallbackValue(MealType.breakfast);
    registerFallbackValue(_log());
  });

  setUp(() {
    getDaily = _MockGetDaily();
    logFood = _MockLogFood();
    updateFoodLog = _MockUpdateFoodLog();
    deleteFoodLog = _MockDeleteFoodLog();
    copyFoodLogs = _MockCopyFoodLogs();
    logWater = _MockLogWater();
    deleteWaterLog = _MockDeleteWaterLog();
    deleteMealPlan = _MockDeleteMealPlan();
    watchChanges = _MockWatchChanges();
    changes = StreamController<void>.broadcast();

    when(() => watchChanges()).thenAnswer((_) => changes.stream);
    when(() => getDaily(any()))
        .thenAnswer((invocation) async => _dayOf(invocation.positionalArguments.first as DateTime));
    when(
      () => logFood(
        date: any(named: 'date'),
        mealType: any(named: 'mealType'),
        portions: any(named: 'portions'),
      ),
    ).thenAnswer((_) async => const []);
  });

  tearDown(() => changes.close());

  DietCubit build() => DietCubit(
    getDaily,
    DietDiaryUseCases(
      logFood: logFood,
      updateFoodLog: updateFoodLog,
      deleteFoodLog: deleteFoodLog,
      copyFoodLogs: copyFoodLogs,
      logWater: logWater,
      deleteWaterLog: deleteWaterLog,
      deleteMealPlan: deleteMealPlan,
    ),
    _MockFoodSearch(),
    watchChanges,
    // Meio da tarde: o dia exibido é só a data.
    now: () => DateTime(2026, 11, 30, 15, 42),
  );

  test('carrega o dia de hoje', () async {
    final cubit = build();
    await cubit.load();

    expect(cubit.state.date, _today);
    expect(cubit.state.isToday, isTrue);
    expect(cubit.state.status, DietStatus.success);
    expect(cubit.state.daily, _dayOf(_today));
    verify(() => getDaily(_today)).called(1);
    await cubit.close();
  });

  test('navega para dias anteriores, mas não passa de hoje', () async {
    final cubit = build();
    await cubit.load();

    cubit.previousDay();
    await pumpEventQueue();
    expect(cubit.state.date, DateTime(2026, 11, 29));
    expect(cubit.state.daily?.date, DateTime(2026, 11, 29));

    cubit
      ..nextDay()
      ..nextDay();
    await pumpEventQueue();
    expect(cubit.state.date, _today);
    verify(() => getDaily(_today)).called(2);
    await cubit.close();
  });

  test('mantém o dia na tela quando um recarregamento falha', () async {
    final cubit = build();
    await cubit.load();

    when(() => getDaily(any())).thenThrow(const NetworkException('Sem conexão.'));
    await cubit.load();

    expect(cubit.state.status, DietStatus.failure);
    expect(cubit.state.errorMessage, 'Sem conexão.');
    expect(cubit.state.daily, _dayOf(_today));
    await cubit.close();
  });

  test('recarrega quando a dieta muda (aqui ou em outra tela)', () async {
    final cubit = build();
    await cubit.load();

    changes.add(null);
    await pumpEventQueue();

    verify(() => getDaily(_today)).called(2);
    await cubit.close();
  });

  test('registra a refeição como planejada no dia exibido', () async {
    final cubit = build();
    await cubit.load();

    final logged = await cubit.logPlannedMeal(_breakfast);

    expect(logged, isTrue);
    expect(cubit.state.savingMeal, isNull);
    verify(
      () => logFood(
        date: _today,
        mealType: MealType.breakfast,
        portions: const [FoodPortion(foodId: 8, quantity: 50)],
      ),
    ).called(1);
    await cubit.close();
  });

  test('mostra a falha ao registrar sem perder o dia', () async {
    when(
      () => logFood(
        date: any(named: 'date'),
        mealType: any(named: 'mealType'),
        portions: any(named: 'portions'),
      ),
    ).thenThrow(const ValidationException('Um ou mais alimentos informados não existem.'));

    final cubit = build();
    await cubit.load();

    const food = Food(id: 99, name: 'Inexistente', per100g: Nutrients.zero);
    final logged = await cubit.logFood(MealType.lunch, food, 100);

    expect(logged, isFalse);
    expect(cubit.state.savingMeal, isNull);
    expect(cubit.state.actionError, 'Um ou mais alimentos informados não existem.');
    expect(cubit.state.daily, _dayOf(_today));
    await cubit.close();
  });

  test('move um registro para outra refeição', () async {
    when(
      () => updateFoodLog(
        any(),
        quantity: any(named: 'quantity'),
        mealType: any(named: 'mealType'),
      ),
    ).thenAnswer((_) async => _log(mealType: MealType.dinner));
    final cubit = build();
    await cubit.load();

    expect(await cubit.updateLog(_log(), mealType: MealType.dinner), isTrue);
    expect(cubit.state.busyLogId, isNull);
    verify(() => updateFoodLog(_log(), mealType: MealType.dinner)).called(1);
    await cubit.close();
  });

  test('exclui um registro do diário', () async {
    when(() => deleteFoodLog(7)).thenAnswer((_) async {});
    final cubit = build();
    await cubit.load();

    expect(await cubit.deleteLog(_log()), isTrue);
    expect(cubit.state.busyLogId, isNull);
    verify(() => deleteFoodLog(7)).called(1);
    await cubit.close();
  });

  test('copia uma refeição de outro dia para o dia exibido', () async {
    when(
      () => copyFoodLogs(
        from: any(named: 'from'),
        to: any(named: 'to'),
        mealType: any(named: 'mealType'),
      ),
    ).thenAnswer((_) async => [_log(), _log()]);
    final cubit = build();
    await cubit.load();

    final copied = await cubit.copyFrom(DateTime(2026, 11, 28, 9), mealType: MealType.lunch);

    expect(copied, 2);
    expect(cubit.state.isCopying, isFalse);
    verify(() => copyFoodLogs(from: DateTime(2026, 11, 28), to: _today, mealType: MealType.lunch))
        .called(1);
    await cubit.close();
  });

  test('registra água e desfaz o último copo', () async {
    when(
      () => logWater(
        date: any(named: 'date'),
        amount: any(named: 'amount'),
      ),
    ).thenAnswer((_) async {});
    when(() => deleteWaterLog(any())).thenAnswer((_) async {});
    final cubit = build();
    await cubit.load();

    expect(await cubit.logWater(500), isTrue);
    verify(() => logWater(date: _today, amount: 500)).called(1);

    expect(await cubit.undoLastWater(), isTrue);
    verify(() => deleteWaterLog(2)).called(1);
    expect(cubit.state.isSavingWater, isFalse);
    await cubit.close();
  });

  test('ignora uma nova ação enquanto outra está em andamento', () async {
    final pending = Completer<void>();
    when(
      () => logWater(
        date: any(named: 'date'),
        amount: any(named: 'amount'),
      ),
    ).thenAnswer((_) => pending.future);
    final cubit = build();
    await cubit.load();

    final first = cubit.logWater(200);
    expect(await cubit.deleteLog(_log()), isFalse);
    verifyNever(() => deleteFoodLog(any()));

    pending.complete();
    expect(await first, isTrue);
    await cubit.close();
  });
}
