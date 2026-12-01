import '../../domain/entities/meal_type.dart';
import '../../domain/entities/nutrition_targets.dart';

/// Corpo de `POST /api/mealplans/generate` (`GenerateMealPlanCommand`).
class GenerateMealPlanRequest {
  const GenerateMealPlanRequest({required this.targets, required this.mealTypes, this.preferences});

  final NutritionTargets targets;
  final List<MealType> mealTypes;
  final String? preferences;

  Map<String, dynamic> toJson() {
    final preferences = this.preferences?.trim();

    return {
      'calorieTarget': targets.calories,
      'proteinTarget': targets.protein,
      'carbohydrateTarget': targets.carbohydrates,
      'fatTarget': targets.fat,
      'mealTypes': [for (final mealType in mealTypes) mealType.apiValue],
      'preferences': preferences == null || preferences.isEmpty ? null : preferences,
    };
  }
}
