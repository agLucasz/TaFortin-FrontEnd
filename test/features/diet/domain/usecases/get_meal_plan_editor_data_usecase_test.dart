import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan_draft.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';
import 'package:tafortin/features/diet/domain/repositories/diet_repository.dart';
import 'package:tafortin/features/diet/domain/usecases/get_meal_plan_editor_data_usecase.dart';

class _MockDietRepository extends Mock implements DietRepository {}

const _suggested = NutritionTargets(calories: 3010, protein: 160, carbohydrates: 404, fat: 84);

const _plan = MealPlan(
  id: 1,
  name: 'Dieta de ganho',
  targets: NutritionTargets(calories: 2800, protein: 170, carbohydrates: 350, fat: 80),
);

void main() {
  late _MockDietRepository repository;

  setUp(() {
    repository = _MockDietRepository();
    when(() => repository.getSuggestedTargets()).thenAnswer((_) async => _suggested);
  });

  test('sem plano, o rascunho começa com as metas sugeridas pelo perfil', () async {
    when(() => repository.getMealPlan()).thenAnswer((_) async => null);

    final data = await GetMealPlanEditorDataUseCase(repository)();

    expect(data.isEditing, isFalse);
    expect(data.suggestedTargets, _suggested);
    expect(data.draft, const MealPlanDraft(targets: _suggested));
  });

  test('sem plano nem perfil, usa as metas padrão', () async {
    when(() => repository.getMealPlan()).thenAnswer((_) async => null);
    when(() => repository.getSuggestedTargets()).thenAnswer((_) async => null);

    final data = await GetMealPlanEditorDataUseCase(repository)();

    expect(data.suggestedTargets, isNull);
    expect(data.draft.targets, NutritionTargets.fallback);
  });

  test('com plano, edita o plano existente', () async {
    when(() => repository.getMealPlan()).thenAnswer((_) async => _plan);

    final data = await GetMealPlanEditorDataUseCase(repository)();

    expect(data.isEditing, isTrue);
    expect(data.draft.name, 'Dieta de ganho');
    expect(data.draft.targets, _plan.targets);
    expect(data.suggestedTargets, _suggested);
  });
}
