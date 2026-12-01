import '../entities/meal_plan.dart';
import '../entities/meal_type.dart';
import '../entities/nutrition_targets.dart';
import '../repositories/diet_repository.dart';

/// Plano sugerido pela IA (Premium); não é salvo até o usuário revisar.
class GenerateMealPlanUseCase {
  const GenerateMealPlanUseCase(this._repository);

  final DietRepository _repository;

  Future<MealPlan> call({
    required NutritionTargets targets,
    required List<MealType> mealTypes,
    String? preferences,
  }) {
    return _repository.generateMealPlan(
      targets: targets,
      mealTypes: [...mealTypes]..sort((a, b) => a.index.compareTo(b.index)),
      preferences: preferences,
    );
  }
}
