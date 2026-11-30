import '../entities/meal_plan.dart';
import '../entities/meal_plan_draft.dart';
import '../entities/meal_plan_editor_data.dart';
import '../entities/nutrition_targets.dart';
import '../repositories/diet_repository.dart';

/// Carrega o plano (se existir) e as metas sugeridas pelo perfil. Sem plano,
/// o rascunho já começa com as metas sugeridas.
class GetMealPlanEditorDataUseCase {
  const GetMealPlanEditorDataUseCase(this._repository);

  final DietRepository _repository;

  Future<MealPlanEditorData> call() async {
    MealPlan? plan;
    NutritionTargets? suggestedTargets;

    await Future.wait([
      _repository.getMealPlan().then((value) => plan = value),
      _repository.getSuggestedTargets().then((value) => suggestedTargets = value),
    ]);

    return MealPlanEditorData(
      draft: plan == null
          ? MealPlanDraft(targets: suggestedTargets ?? NutritionTargets.fallback)
          : MealPlanDraft.fromPlan(plan!),
      isEditing: plan != null,
      suggestedTargets: suggestedTargets,
    );
  }
}
