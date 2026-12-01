import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/food_draft.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_history.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';
import 'package:tafortin/features/diet/domain/repositories/diet_repository.dart';
import 'package:tafortin/features/diet/domain/usecases/generate_meal_plan_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/get_nutrition_history_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/save_food_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/search_external_foods_usecase.dart';

class _MockDietRepository extends Mock implements DietRepository {}

const _food = Food(id: 1, name: 'Bolo', per100g: Nutrients.zero);

void main() {
  late _MockDietRepository repository;

  setUpAll(() {
    registerFallbackValue(const FoodDraft());
    registerFallbackValue(DateTime(2000));
    registerFallbackValue(NutritionTargets.fallback);
  });

  setUp(() => repository = _MockDietRepository());

  test('SaveFood descarta medidas em branco e cria ou atualiza', () async {
    when(() => repository.createFood(any())).thenAnswer((_) async => _food);
    when(() => repository.updateFood(any(), any())).thenAnswer((_) async => _food);

    const draft = FoodDraft(
      name: ' Bolo ',
      servings: [
        FoodServingDraft(description: ' 1 fatia ', quantity: 60),
        FoodServingDraft(),
      ],
    );

    await SaveFoodUseCase(repository)(draft);
    final created = verify(() => repository.createFood(captureAny())).captured.single as FoodDraft;
    expect(created.name, 'Bolo');
    expect(created.servings, const [FoodServingDraft(description: '1 fatia', quantity: 60)]);

    await SaveFoodUseCase(repository)(draft, foodId: 9);
    verify(() => repository.updateFood(9, any())).called(1);
  });

  test('GetNutritionHistory pede os últimos N dias inteiros', () async {
    when(
      () => repository.getHistory(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => NutritionHistory(from: DateTime(2026), to: DateTime(2026)));

    await GetNutritionHistoryUseCase(repository)(until: DateTime(2026, 12, 3, 22, 30), days: 7);

    verify(() => repository.getHistory(from: DateTime(2026, 11, 27), to: DateTime(2026, 12, 3)))
        .called(1);
  });

  test('SearchExternalFoods só consulta com 3 letras ou mais', () async {
    when(() => repository.searchExternalFoods(any())).thenAnswer((_) async => const []);
    final useCase = SearchExternalFoodsUseCase(repository);

    expect(await useCase(' io '), isEmpty);
    verifyNever(() => repository.searchExternalFoods(any()));

    await useCase(' iogurte ');
    verify(() => repository.searchExternalFoods('iogurte')).called(1);
  });

  test('GenerateMealPlan manda as refeições na ordem do dia', () async {
    when(
      () => repository.generateMealPlan(
        targets: any(named: 'targets'),
        mealTypes: any(named: 'mealTypes'),
        preferences: any(named: 'preferences'),
      ),
    ).thenAnswer(
      (_) async => const MealPlan(id: 0, name: 'IA', targets: NutritionTargets.fallback),
    );

    await GenerateMealPlanUseCase(repository)(
      targets: NutritionTargets.fallback,
      mealTypes: const [MealType.dinner, MealType.breakfast],
    );

    verify(
      () => repository.generateMealPlan(
        targets: NutritionTargets.fallback,
        mealTypes: const [MealType.breakfast, MealType.dinner],
      ),
    ).called(1);
  });
}
