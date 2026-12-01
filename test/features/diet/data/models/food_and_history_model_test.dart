import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/diet/data/models/food_model.dart';
import 'package:tafortin/features/diet/data/models/nutrition_history_model.dart';
import 'package:tafortin/features/diet/data/models/save_food_request.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/food_draft.dart';

void main() {
  test('FoodDto com origem, dono e medidas em ordem crescente', () {
    // Resposta real de `GET /api/foods?search=fermentacao`.
    final food = FoodModel.fromJson({
      'foodId': 59,
      'name': 'Pão de fermentação natural',
      'source': 3,
      'isCustom': true,
      'calories': 260.00,
      'protein': 9.00,
      'carbohydrates': 50.00,
      'fat': 2.00,
      'servings': [
        {'foodServingId': 64, 'description': '1 pão inteiro', 'quantity': 500.00},
        {'foodServingId': 63, 'description': '1 fatia', 'quantity': 40.00},
      ],
    }).toEntity();

    expect(food.source, FoodSource.user);
    expect(food.isCustom, isTrue);
    expect(food.servings.map((serving) => serving.description), ['1 fatia', '1 pão inteiro']);
    expect(food.nutrientsFor(40).calories, closeTo(104, 0.001));
  });

  test('ExternalFoodDto do Open Food Facts', () {
    final product = ExternalFoodModel.fromJson({
      'externalId': '7891999009739',
      'name': 'Iogurte Grego Flocos Vigor Pote 100g',
      'brand': 'Vigor',
    }).toEntity();

    expect(
      product,
      const ExternalFood(
        barcode: '7891999009739',
        name: 'Iogurte Grego Flocos Vigor Pote 100g',
        brand: 'Vigor',
      ),
    );
  });

  test('NutritionHistoryDto com metas, médias e dias em ordem', () {
    final history = NutritionHistoryModel.fromJson({
      'from': '2026-11-24',
      'to': '2026-11-30',
      'targets': {
        'calorieTarget': 3010,
        'proteinTarget': 160,
        'carbohydrateTarget': 404,
        'fatTarget': 84,
        'waterTarget': 2800,
      },
      'days': [
        {
          'date': '2026-11-30',
          'consumed': {'calories': 366.5, 'protein': 50.5, 'carbohydrates': 28.1, 'fat': 4.0},
          'water': 500,
          'logCount': 2,
        },
        {
          'date': '2026-11-29',
          'consumed': {'calories': 644.5, 'protein': 57.0, 'carbohydrates': 85.5, 'fat': 5.6},
          'water': 0,
          'logCount': 3,
        },
      ],
      'average': {'calories': 505.5, 'protein': 53.8, 'carbohydrates': 56.8, 'fat': 4.8},
      'averageWater': 500,
      'loggedDays': 2,
      'daysWithinCalorieTarget': 0,
    }).toEntity();

    expect(history.targets?.water, 2800);
    expect(history.days.first.date, DateTime(2026, 11, 29));
    expect(history.days.last.water, 500);
    expect(history.maxCalories, 644.5);
    expect(history.average.calories, 505.5);
  });

  test('corpo do CreateFoodCommand', () {
    const draft = FoodDraft(
      name: '  Pão de fermentação natural ',
      calories: 260,
      protein: 9,
      carbohydrates: 50,
      fat: 2,
      servings: [FoodServingDraft(localId: 3, description: ' 1 fatia ', quantity: 40)],
    );

    expect(SaveFoodRequest(draft).toJson(), {
      'name': 'Pão de fermentação natural',
      'calories': 260.0,
      'protein': 9.0,
      'carbohydrates': 50.0,
      'fat': 2.0,
      'servings': [
        {'description': '1 fatia', 'quantity': 40.0},
      ],
    });
  });
}
