import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/diet/data/models/daily_nutrition_model.dart';
import 'package:tafortin/features/diet/domain/entities/daily_nutrition.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';

/// Resposta real de `GET /api/foodlogs/daily` (resumida).
Map<String, dynamic> _json() => {
  'date': '2026-11-30',
  'mealPlanId': 1,
  'targets': {
    'calorieTarget': 3030,
    'proteinTarget': 160,
    'carbohydrateTarget': 403,
    'fatTarget': 84,
  },
  'consumed': {'calories': 413.6, 'protein': 18.9, 'carbohydrates': 61.1, 'fat': 11.2},
  'water': {
    'consumed': 800,
    'target': 2800,
    'logs': [
      {'waterLogId': 1, 'amount': 500, 'date': '2026-11-30', 'createdDate': '2026-11-30T19:06:58Z'},
      {'waterLogId': 3, 'amount': 300, 'date': '2026-11-30', 'createdDate': '2026-11-30T19:10:00Z'},
    ],
  },
  'meals': [
    {
      'mealType': 1,
      'time': '07:00:00',
      'plannedItems': [
        {
          'mealItemId': 1,
          'foodId': 8,
          'foodName': 'Pão francês',
          'quantity': 50.00,
          'nutrients': {'calories': 150.0, 'protein': 4.0, 'carbohydrates': 29.3, 'fat': 1.6},
        },
      ],
      'plannedNutrients': {'calories': 150.0, 'protein': 4.0, 'carbohydrates': 29.3, 'fat': 1.6},
      'logs': [
        {
          'foodLogId': 1,
          'foodId': 8,
          'foodName': 'Pão francês',
          'mealType': 1,
          'quantity': 50,
          'date': '2026-11-30',
          'nutrients': {'calories': 150.0, 'protein': 4.0, 'carbohydrates': 29.3, 'fat': 1.6},
        },
      ],
      'consumedNutrients': {'calories': 150.0, 'protein': 4.0, 'carbohydrates': 29.3, 'fat': 1.6},
    },
    {
      'mealType': 4,
      'time': null,
      'plannedItems': [],
      'plannedNutrients': {'calories': 0, 'protein': 0, 'carbohydrates': 0, 'fat': 0},
      'logs': [
        {
          'foodLogId': 3,
          'foodId': 35,
          'foodName': 'Banana prata',
          'mealType': 4,
          'quantity': 120.00,
          'date': '2026-11-30',
          'nutrients': {'calories': 117.6, 'protein': 1.6, 'carbohydrates': 31.2, 'fat': 0.1},
        },
      ],
      'consumedNutrients': {'calories': 117.6, 'protein': 1.6, 'carbohydrates': 31.2, 'fat': 0.1},
    },
  ],
};

void main() {
  test('converte o resumo do dia com metas, consumo e refeições', () {
    final daily = DailyNutritionModel.fromJson(_json()).toEntity();

    expect(daily.date, DateTime(2026, 11, 30));
    expect(daily.hasMealPlan, isTrue);
    expect(
      daily.targets,
      const NutritionTargets(calories: 3030, protein: 160, carbohydrates: 403, fat: 84),
    );
    expect(
      daily.consumed,
      const Nutrients(calories: 413.6, protein: 18.9, carbohydrates: 61.1, fat: 11.2),
    );

    expect(daily.water.consumed, 800);
    expect(daily.water.target, 2800);
    expect(daily.water.lastLog, const WaterLog(id: 3, amount: 300));

    final breakfast = daily.meals.first;
    expect(breakfast.mealType, MealType.breakfast);
    expect(breakfast.time, const Duration(hours: 7));
    expect(breakfast.isPlanned, isTrue);
    expect(breakfast.isLogged, isTrue);
    expect(breakfast.plannedItems.single.quantity, 50);
    expect(breakfast.logs.single.foodName, 'Pão francês');

    final snack = daily.meals.last;
    expect(snack.mealType, MealType.afternoonSnack);
    expect(snack.time, isNull);
    expect(snack.isPlanned, isFalse);
    expect(snack.logs.single.date, DateTime(2026, 11, 30));
  });

  test('sem plano nem perfil não há metas', () {
    final daily = DailyNutritionModel.fromJson({
      'date': '2026-11-30',
      'mealPlanId': null,
      'targets': null,
      'consumed': {'calories': 0, 'protein': 0, 'carbohydrates': 0, 'fat': 0},
      'meals': [],
    }).toEntity();

    expect(daily.hasMealPlan, isFalse);
    expect(daily.targets, isNull);
    expect(daily.water, DailyWater.empty);
    expect(daily.meals, isEmpty);
    expect(daily.otherMealTypes, MealType.values);
  });

  test('ignora refeições de tipos que o app não conhece', () {
    final json = _json();
    (json['meals'] as List).add({'mealType': 99, 'plannedItems': [], 'logs': []});

    final daily = DailyNutritionModel.fromJson(json).toEntity();

    expect(daily.meals.map((meal) => meal.mealType), [MealType.breakfast, MealType.afternoonSnack]);
    expect(daily.otherMealTypes, [
      MealType.morningSnack,
      MealType.lunch,
      MealType.dinner,
      MealType.supper,
    ]);
  });
}
