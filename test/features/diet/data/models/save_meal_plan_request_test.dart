import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/diet/data/models/log_food_request.dart';
import 'package:tafortin/features/diet/data/models/save_meal_plan_request.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan_draft.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';

const _arroz = Food(
  id: 1,
  name: 'Arroz branco cozido',
  per100g: Nutrients(calories: 128, protein: 2.5, carbohydrates: 28.1, fat: 0.2),
);

void main() {
  test('monta o corpo do CreateMealPlanCommand', () {
    final draft = MealPlanDraft(
      name: '  Dieta de ganho  ',
      targets: const NutritionTargets(calories: 3000, protein: 160, carbohydrates: 400, fat: 80),
      meals: [
        MealDraft(
          mealType: MealType.lunch,
          time: const Duration(hours: 12, minutes: 30),
          items: [MealItemDraft.fromFood(_arroz, 200)],
        ),
        const MealDraft(mealType: MealType.supper),
      ],
    );

    expect(SaveMealPlanRequest(draft).toJson(), {
      'name': 'Dieta de ganho',
      'calorieTarget': 3000,
      'proteinTarget': 160,
      'carbohydrateTarget': 400,
      'fatTarget': 80,
      'waterTarget': null,
      'meals': [
        {
          'mealType': 3,
          'time': '12:30:00',
          'items': [
            {'foodId': 1, 'quantity': 200.0},
          ],
        },
        {'mealType': 6, 'time': null, 'items': <Map<String, dynamic>>[]},
      ],
    });
  });

  test('envia só a data local no registro do diário', () {
    final request = LogFoodRequest(
      date: DateTime(2026, 3, 5, 23, 59),
      mealType: MealType.dinner,
      portions: const [FoodPortion(foodId: 1, quantity: 150)],
    );

    expect(request.toJson(), {
      'date': '2026-03-05',
      'mealType': 5,
      'items': [
        {'foodId': 1, 'quantity': 150.0},
      ],
    });
  });
}
