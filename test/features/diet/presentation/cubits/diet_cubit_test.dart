import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/diet/domain/entities/daily_nutrition.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/usecases/delete_food_log_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/delete_meal_plan_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/get_daily_nutrition_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/log_food_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/search_foods_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/watch_diet_changes_usecase.dart';
import 'package:tafortin/features/diet/presentation/cubits/diet_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/diet_state.dart';

class _MockGetDaily extends Mock implements GetDailyNutritionUseCase {}

class _MockLogFood extends Mock implements LogFoodUseCase {}

class _MockDeleteFoodLog extends Mock implements DeleteFoodLogUseCase {}

class _MockDeleteMealPlan extends Mock implements DeleteMealPlanUseCase {}

class _MockSearchFoods extends Mock implements SearchFoodsUseCase {}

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

DailyNutrition _dayOf(DateTime date) =>
    DailyNutrition(date: date, hasMealPlan: true, meals: const [_breakfast]);

void main() {
  late _MockGetDaily getDaily;
  late _MockLogFood logFood;
  late _MockDeleteFoodLog deleteFoodLog;
  late _MockDeleteMealPlan deleteMealPlan;
  late _MockSearchFoods searchFoods;
  late _MockWatchChanges watchChanges;
  late StreamController<void> changes;

  setUpAll(() {
    registerFallbackValue(DateTime(2000));
    registerFallbackValue(MealType.breakfast);
  });

  setUp(() {
    getDaily = _MockGetDaily();
    logFood = _MockLogFood();
    deleteFoodLog = _MockDeleteFoodLog();
    deleteMealPlan = _MockDeleteMealPlan();
    searchFoods = _MockSearchFoods();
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
    logFood,
    deleteFoodLog,
    deleteMealPlan,
    searchFoods,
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

  test('registra a refeição como planejada e recarrega o dia', () async {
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
    verify(() => getDaily(_today)).called(2);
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

  test('exclui um registro do diário', () async {
    when(() => deleteFoodLog(7)).thenAnswer((_) async {});
    final cubit = build();
    await cubit.load();

    final log = FoodLog(
      id: 7,
      foodId: 8,
      foodName: 'Pão francês',
      mealType: MealType.breakfast,
      quantity: 50,
      date: _today,
      nutrients: Nutrients.zero,
    );

    expect(await cubit.deleteLog(log), isTrue);
    expect(cubit.state.deletingLogId, isNull);
    verify(() => deleteFoodLog(7)).called(1);
    await cubit.close();
  });

  test('recarrega quando o plano muda em outra tela', () async {
    final cubit = build();
    await cubit.load();

    changes.add(null);
    await pumpEventQueue();

    verify(() => getDaily(_today)).called(2);
    await cubit.close();
  });
}
