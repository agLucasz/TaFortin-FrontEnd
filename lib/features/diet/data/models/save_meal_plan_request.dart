import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/meal_plan_draft.dart';
import 'nutrition_targets_model.dart';

/// Corpo de `POST /api/mealplans/me` e `PUT /api/mealplans/me`
/// (`CreateMealPlanCommand` / `UpdateMealPlanCommand`).
class SaveMealPlanRequest {
  const SaveMealPlanRequest(this.draft);

  final MealPlanDraft draft;

  Map<String, dynamic> toJson() {
    return {
      'name': draft.name.trim(),
      ...NutritionTargetsModel.toJson(draft.targets),
      'meals': [
        for (final meal in draft.meals)
          {
            'mealType': meal.mealType.apiValue,
            'time': meal.time == null ? null : AppDateUtils.toApiTime(meal.time!),
            'items': [
              for (final item in meal.items) {'foodId': item.foodId, 'quantity': item.quantity},
            ],
          },
      ],
    };
  }
}
