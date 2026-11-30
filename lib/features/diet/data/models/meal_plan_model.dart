import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/meal_type.dart';
import 'nutrients_model.dart';
import 'nutrition_targets_model.dart';

/// `MealPlanDto` de `GET /api/mealplans/me`.
class MealPlanModel {
  const MealPlanModel({
    required this.mealPlanId,
    required this.name,
    required this.targets,
    required this.meals,
    required this.nutrients,
  });

  factory MealPlanModel.fromJson(Map<String, dynamic> json) {
    return MealPlanModel(
      mealPlanId: json['mealPlanId'] as int,
      name: json['name'] as String,
      targets: NutritionTargetsModel.fromJson(json),
      meals: [
        for (final item in json['meals'] as List? ?? const [])
          MealModel.fromJson(item as Map<String, dynamic>),
      ],
      nutrients: NutrientsModel.fromJson(json['nutrients'] as Map<String, dynamic>?),
    );
  }

  final int mealPlanId;
  final String name;
  final NutritionTargetsModel targets;
  final List<MealModel> meals;
  final NutrientsModel nutrients;

  MealPlan toEntity() => MealPlan(
    id: mealPlanId,
    name: name,
    targets: targets.toEntity(),
    // Refeições de um tipo que o app não conhece são ignoradas.
    meals: [for (final meal in meals) ?meal.toEntity()]
      ..sort((a, b) => a.mealType.index.compareTo(b.mealType.index)),
    nutrients: nutrients.toEntity(),
  );
}

/// `MealDto`. `time` vem como `TimeOnly` (`07:30:00`).
class MealModel {
  const MealModel({
    required this.mealId,
    required this.mealType,
    this.time,
    required this.items,
    required this.nutrients,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      mealId: json['mealId'] as int,
      mealType: json['mealType'] as int,
      time: json['time'] as String?,
      items: [
        for (final item in json['items'] as List? ?? const [])
          MealItemModel.fromJson(item as Map<String, dynamic>),
      ],
      nutrients: NutrientsModel.fromJson(json['nutrients'] as Map<String, dynamic>?),
    );
  }

  final int mealId;
  final int mealType;
  final String? time;
  final List<MealItemModel> items;
  final NutrientsModel nutrients;

  /// `null` quando o tipo de refeição não é conhecido pelo app.
  PlannedMeal? toEntity() {
    final type = MealType.fromApi(mealType);
    if (type == null) {
      return null;
    }

    return PlannedMeal(
      id: mealId,
      mealType: type,
      time: parseTime(time),
      items: [for (final item in items) item.toEntity()],
      nutrients: nutrients.toEntity(),
    );
  }

  static Duration? parseTime(String? value) =>
      value == null || value.isEmpty ? null : AppDateUtils.parseApiTime(value);
}

/// `MealItemDto`; `quantity` em gramas.
class MealItemModel {
  const MealItemModel({
    required this.mealItemId,
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.nutrients,
  });

  factory MealItemModel.fromJson(Map<String, dynamic> json) {
    return MealItemModel(
      mealItemId: json['mealItemId'] as int,
      foodId: json['foodId'] as int,
      foodName: json['foodName'] as String? ?? '',
      quantity: (json['quantity'] as num).toDouble(),
      nutrients: NutrientsModel.fromJson(json['nutrients'] as Map<String, dynamic>?),
    );
  }

  final int mealItemId;
  final int foodId;
  final String foodName;
  final double quantity;
  final NutrientsModel nutrients;

  MealPlanItem toEntity() => MealPlanItem(
    id: mealItemId,
    foodId: foodId,
    foodName: foodName,
    quantity: quantity,
    nutrients: nutrients.toEntity(),
  );
}
