import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan_draft.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan_editor_data.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';
import 'package:tafortin/features/diet/domain/usecases/food_search_usecases.dart';
import 'package:tafortin/features/diet/domain/usecases/generate_meal_plan_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/get_meal_plan_editor_data_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/save_meal_plan_usecase.dart';
import 'package:tafortin/features/diet/presentation/cubits/meal_plan_editor_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/meal_plan_editor_state.dart';

class _MockGetData extends Mock implements GetMealPlanEditorDataUseCase {}

class _MockSaveMealPlan extends Mock implements SaveMealPlanUseCase {}

class _MockFoodSearch extends Mock implements FoodSearchUseCases {}

class _MockGenerateMealPlan extends Mock implements GenerateMealPlanUseCase {}

const _suggested = NutritionTargets(calories: 3010, protein: 160, carbohydrates: 404, fat: 84);

const _arroz = Food(
  id: 1,
  name: 'Arroz branco cozido',
  per100g: Nutrients(calories: 128, protein: 2.5, carbohydrates: 28.1, fat: 0.2),
);

const _frango = Food(
  id: 18,
  name: 'Peito de frango grelhado',
  per100g: Nutrients(calories: 159, protein: 32, carbohydrates: 0, fat: 2.5),
);

const _savedPlan = MealPlan(id: 1, name: 'Minha dieta', targets: _suggested);

void main() {
  late _MockGetData getData;
  late _MockSaveMealPlan saveMealPlan;
  late _MockFoodSearch foodSearch;
  late _MockGenerateMealPlan generateMealPlan;

  setUpAll(() {
    registerFallbackValue(const MealPlanDraft());
    registerFallbackValue(_suggested);
  });

  setUp(() {
    getData = _MockGetData();
    saveMealPlan = _MockSaveMealPlan();
    foodSearch = _MockFoodSearch();
    generateMealPlan = _MockGenerateMealPlan();

    when(() => getData()).thenAnswer(
      (_) async => const MealPlanEditorData(
        draft: MealPlanDraft(targets: _suggested),
        isEditing: false,
        suggestedTargets: _suggested,
      ),
    );
    when(() => saveMealPlan(any(), isEditing: any(named: 'isEditing')))
        .thenAnswer((_) async => _savedPlan);
  });

  Future<MealPlanEditorCubit> loadedCubit() async {
    final cubit = MealPlanEditorCubit(getData, saveMealPlan, foodSearch, generateMealPlan);
    await cubit.load();
    return cubit;
  }

  test('abre um plano novo com as metas sugeridas e sem alterações', () async {
    final cubit = await loadedCubit();

    expect(cubit.state.status, MealPlanEditorStatus.ready);
    expect(cubit.state.isEditing, isFalse);
    expect(cubit.state.draft.targets, _suggested);
    expect(cubit.state.hasUnsavedChanges, isFalse);
    expect(cubit.state.canApplySuggestion, isFalse);
  });

  test('mostra a falha ao abrir e tenta de novo', () async {
    when(() => getData()).thenThrow(const NetworkException('Sem conexão.'));

    final cubit = MealPlanEditorCubit(getData, saveMealPlan, foodSearch, generateMealPlan);
    await cubit.load();

    expect(cubit.state.status, MealPlanEditorStatus.failure);
    expect(cubit.state.errorMessage, 'Sem conexão.');

    when(
      () => getData(),
    ).thenAnswer((_) async => const MealPlanEditorData(draft: MealPlanDraft(), isEditing: false));
    await cubit.retry();

    expect(cubit.state.status, MealPlanEditorStatus.ready);
  });

  test('altera as metas e volta para a sugestão do perfil', () async {
    final cubit = await loadedCubit();

    cubit.targetChanged(MealPlanEditorCubit.caloriesField, '2500');
    cubit.targetChanged(MealPlanEditorCubit.proteinField, '');

    expect(cubit.state.draft.targets.calories, 2500);
    expect(cubit.state.draft.targets.protein, 0);
    expect(cubit.state.canApplySuggestion, isTrue);

    cubit.applySuggestedTargets();

    expect(cubit.state.draft.targets, _suggested);
    expect(cubit.state.hasUnsavedChanges, isFalse);
  });

  test('adiciona refeições na ordem do dia e soma porções do mesmo alimento', () async {
    final cubit = await loadedCubit();

    cubit
      ..addMeal(MealType.dinner)
      ..addMeal(MealType.breakfast)
      ..addMeal(MealType.dinner)
      ..addFood(MealType.dinner, _arroz, 100)
      ..addFood(MealType.dinner, _frango, 150)
      ..addFood(MealType.dinner, _arroz, 50);

    final meals = cubit.state.draft.meals;
    expect(meals.map((meal) => meal.mealType), [MealType.breakfast, MealType.dinner]);
    expect(meals.first.time, MealType.breakfast.defaultTime);

    final dinner = meals.last;
    expect(dinner.items.map((item) => item.foodName), [
      'Arroz branco cozido',
      'Peito de frango grelhado',
    ]);
    expect(dinner.items.first.quantity, 150);
    expect(dinner.nutrients.calories, closeTo(192 + 238.5, 0.001));
  });

  test('edita a porção, remove alimentos e refeições', () async {
    final cubit = await loadedCubit();

    cubit
      ..addMeal(MealType.lunch)
      ..addFood(MealType.lunch, _arroz, 100)
      ..addFood(MealType.lunch, _frango, 100)
      ..updateItemQuantity(MealType.lunch, 1, 200)
      ..removeItem(MealType.lunch, 0)
      ..setMealTime(MealType.lunch, const Duration(hours: 13));

    final lunch = cubit.state.draft.mealOf(MealType.lunch)!;
    expect(lunch.items.single.foodId, 18);
    expect(lunch.items.single.quantity, 200);
    expect(lunch.time, const Duration(hours: 13));

    cubit.removeMeal(MealType.lunch);
    expect(cubit.state.draft.meals, isEmpty);
  });

  test('valida nome, metas e refeições antes de chamar a API', () async {
    final cubit = await loadedCubit();

    cubit
      ..nameChanged('  ')
      ..targetChanged(MealPlanEditorCubit.caloriesField, '500')
      ..addMeal(MealType.lunch);
    await cubit.save();

    expect(cubit.state.fieldError(MealPlanEditorCubit.nameField), isNotNull);
    expect(cubit.state.fieldError(MealPlanEditorCubit.caloriesField), isNotNull);
    expect(cubit.state.mealsError, contains('Almoço'));
    verifyNever(() => saveMealPlan(any(), isEditing: any(named: 'isEditing')));
  });

  test('salva o plano novo', () async {
    final cubit = await loadedCubit();

    cubit
      ..addMeal(MealType.lunch)
      ..addFood(MealType.lunch, _arroz, 200);
    await cubit.save();

    expect(cubit.state.isSaved, isTrue);
    expect(cubit.state.hasUnsavedChanges, isFalse);

    final draft =
        verify(() => saveMealPlan(captureAny(), isEditing: false)).captured.single as MealPlanDraft;
    expect(draft.meals.single.items.single.quantity, 200);
  });

  test('mostra os erros de validação da API nos campos e nas refeições', () async {
    when(() => saveMealPlan(any(), isEditing: any(named: 'isEditing'))).thenThrow(
      const ValidationException(
        'Um ou mais erros de validação ocorreram.',
        errors: {
          'CalorieTarget': ['A meta de calorias deve estar entre 800 e 10000 kcal.'],
          'Meals[0].Items[0].Quantity': ['A quantidade deve ser maior que zero.'],
          'UserId': ['Você já tem um plano alimentar.'],
        },
      ),
    );

    final cubit = await loadedCubit();
    cubit
      ..addMeal(MealType.lunch)
      ..addFood(MealType.lunch, _arroz, 200);
    await cubit.save();

    expect(cubit.state.isSaving, isFalse);
    expect(
      cubit.state.fieldError(MealPlanEditorCubit.caloriesField),
      'A meta de calorias deve estar entre 800 e 10000 kcal.',
    );
    expect(cubit.state.mealsError, 'A quantidade deve ser maior que zero.');
    expect(cubit.state.saveError, 'Você já tem um plano alimentar.');
  });

  test('meta de água vazia usa a sugerida pelo peso e é validada quando informada', () async {
    final cubit = await loadedCubit();

    cubit.targetChanged(MealPlanEditorCubit.waterField, '3000');
    expect(cubit.state.draft.targets.water, 3000);

    cubit.targetChanged(MealPlanEditorCubit.waterField, '');
    expect(cubit.state.draft.targets.water, isNull);

    cubit
      ..targetChanged(MealPlanEditorCubit.waterField, '100')
      ..addMeal(MealType.lunch)
      ..addFood(MealType.lunch, _arroz, 100);
    await cubit.save();

    expect(cubit.state.fieldError(MealPlanEditorCubit.waterField), isNotNull);
    verifyNever(() => saveMealPlan(any(), isEditing: any(named: 'isEditing')));
  });

  group('geração com IA', () {
    const generated = MealPlan(
      id: 0,
      name: 'Plano de ganho',
      targets: _suggested,
      meals: [
        PlannedMeal(
          id: 0,
          mealType: MealType.lunch,
          time: Duration(hours: 12, minutes: 30),
          items: [
            MealPlanItem(
              id: 0,
              foodId: 1,
              foodName: 'Arroz branco cozido',
              quantity: 200,
              nutrients: Nutrients(calories: 256, protein: 5, carbohydrates: 56.2, fat: 0.4),
            ),
          ],
        ),
      ],
    );

    void stubGenerate() {
      when(
        () => generateMealPlan(
          targets: any(named: 'targets'),
          mealTypes: any(named: 'mealTypes'),
          preferences: any(named: 'preferences'),
        ),
      ).thenAnswer((_) async => generated);
    }

    test('troca as refeições pelas sugeridas e usa o nome da IA num plano novo', () async {
      stubGenerate();
      final cubit = await loadedCubit();
      cubit.targetChanged(MealPlanEditorCubit.caloriesField, '2800');

      final ok = await cubit.generate(
        mealTypes: const [MealType.lunch],
        preferences: 'sem lactose',
      );

      expect(ok, isTrue);
      expect(cubit.state.isGenerating, isFalse);
      expect(cubit.state.draft.name, 'Plano de ganho');
      expect(cubit.state.draft.targets.calories, 2800);
      expect(cubit.state.draft.meals.single.items.single.quantity, 200);
      expect(cubit.state.hasUnsavedChanges, isTrue);
      verify(
        () => generateMealPlan(
          targets: _suggested.copyWith(calories: 2800),
          mealTypes: const [MealType.lunch],
          preferences: 'sem lactose',
        ),
      ).called(1);
    });

    test('mantém o nome que o usuário digitou', () async {
      stubGenerate();
      final cubit = await loadedCubit();
      cubit.nameChanged('Dieta do verão');

      await cubit.generate(mealTypes: const [MealType.lunch]);

      expect(cubit.state.draft.name, 'Dieta do verão');
    });

    test('quem não é Premium recebe o convite para assinar', () async {
      when(
        () => generateMealPlan(
          targets: any(named: 'targets'),
          mealTypes: any(named: 'mealTypes'),
          preferences: any(named: 'preferences'),
        ),
      ).thenThrow(const ForbiddenException());
      final cubit = await loadedCubit();

      final ok = await cubit.generate(mealTypes: const [MealType.lunch]);

      expect(ok, isFalse);
      expect(cubit.state.isGenerating, isFalse);
      expect(cubit.state.generateError, MealPlanEditorCubit.premiumMessage);
      expect(cubit.state.draft.meals, isEmpty);
    });
  });
}
