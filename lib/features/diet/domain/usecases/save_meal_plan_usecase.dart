import '../entities/meal_plan.dart';
import '../entities/meal_plan_draft.dart';
import '../repositories/diet_repository.dart';

/// Cria o plano, ou atualiza o existente quando [isEditing].
class SaveMealPlanUseCase {
  const SaveMealPlanUseCase(this._repository);

  final DietRepository _repository;

  Future<MealPlan> call(MealPlanDraft draft, {required bool isEditing}) {
    final normalized = draft.copyWith(name: draft.name.trim());

    return isEditing
        ? _repository.updateMealPlan(normalized)
        : _repository.createMealPlan(normalized);
  }
}
