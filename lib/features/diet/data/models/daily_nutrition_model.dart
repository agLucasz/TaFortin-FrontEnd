import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/meal_type.dart';
import 'meal_plan_model.dart';
import 'nutrients_model.dart';
import 'nutrition_targets_model.dart';

/// `DailyNutritionSummaryDto` de `GET /api/foodlogs/daily`.
class DailyNutritionModel {
  const DailyNutritionModel({
    required this.date,
    this.mealPlanId,
    this.targets,
    required this.consumed,
    required this.water,
    required this.meals,
  });

  factory DailyNutritionModel.fromJson(Map<String, dynamic> json) {
    final targets = json['targets'] as Map<String, dynamic>?;

    return DailyNutritionModel(
      date: AppDateUtils.parseApiDate(json['date'] as String),
      mealPlanId: json['mealPlanId'] as int?,
      targets: targets == null ? null : NutritionTargetsModel.fromJson(targets),
      consumed: NutrientsModel.fromJson(json['consumed'] as Map<String, dynamic>?),
      water: DailyWaterModel.fromJson(json['water'] as Map<String, dynamic>?),
      meals: [
        for (final item in json['meals'] as List? ?? const [])
          DailyMealModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final DateTime date;
  final int? mealPlanId;
  final NutritionTargetsModel? targets;
  final NutrientsModel consumed;
  final DailyWaterModel water;
  final List<DailyMealModel> meals;

  DailyNutrition toEntity() => DailyNutrition(
    date: date,
    hasMealPlan: mealPlanId != null,
    targets: targets?.toEntity(),
    consumed: consumed.toEntity(),
    water: water.toEntity(),
    meals: [for (final meal in meals) ?meal.toEntity()],
  );
}

/// `DailyWaterDto`: água do dia em ml.
class DailyWaterModel {
  const DailyWaterModel({required this.consumed, this.target, required this.logs});

  factory DailyWaterModel.fromJson(Map<String, dynamic>? json) {
    return DailyWaterModel(
      consumed: (json?['consumed'] as num? ?? 0).toInt(),
      target: (json?['target'] as num?)?.toInt(),
      logs: [
        for (final item in json?['logs'] as List? ?? const [])
          WaterLogModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final int consumed;
  final int? target;
  final List<WaterLogModel> logs;

  DailyWater toEntity() => DailyWater(
    consumed: consumed,
    target: target,
    logs: [for (final log in logs) log.toEntity()],
  );
}

/// `WaterLogDto`; `amount` em ml.
class WaterLogModel {
  const WaterLogModel({required this.waterLogId, required this.amount});

  factory WaterLogModel.fromJson(Map<String, dynamic> json) {
    return WaterLogModel(
      waterLogId: json['waterLogId'] as int,
      amount: (json['amount'] as num).toInt(),
    );
  }

  final int waterLogId;
  final int amount;

  WaterLog toEntity() => WaterLog(id: waterLogId, amount: amount);
}

/// `DailyMealDto`: o planejado e o registrado de uma refeição do dia.
class DailyMealModel {
  const DailyMealModel({
    required this.mealType,
    this.time,
    required this.plannedItems,
    required this.plannedNutrients,
    required this.logs,
    required this.consumedNutrients,
  });

  factory DailyMealModel.fromJson(Map<String, dynamic> json) {
    return DailyMealModel(
      mealType: json['mealType'] as int,
      time: json['time'] as String?,
      plannedItems: [
        for (final item in json['plannedItems'] as List? ?? const [])
          MealItemModel.fromJson(item as Map<String, dynamic>),
      ],
      plannedNutrients: NutrientsModel.fromJson(json['plannedNutrients'] as Map<String, dynamic>?),
      logs: [
        for (final item in json['logs'] as List? ?? const [])
          FoodLogModel.fromJson(item as Map<String, dynamic>),
      ],
      consumedNutrients: NutrientsModel.fromJson(
        json['consumedNutrients'] as Map<String, dynamic>?,
      ),
    );
  }

  final int mealType;
  final String? time;
  final List<MealItemModel> plannedItems;
  final NutrientsModel plannedNutrients;
  final List<FoodLogModel> logs;
  final NutrientsModel consumedNutrients;

  /// `null` quando o tipo de refeição não é conhecido pelo app.
  DailyMeal? toEntity() {
    final type = MealType.fromApi(mealType);
    if (type == null) {
      return null;
    }

    return DailyMeal(
      mealType: type,
      time: MealModel.parseTime(time),
      plannedItems: [for (final item in plannedItems) item.toEntity()],
      plannedNutrients: plannedNutrients.toEntity(),
      logs: [for (final log in logs) ?log.toEntity()],
      consumedNutrients: consumedNutrients.toEntity(),
    );
  }
}

/// `FoodLogDto`; `quantity` em gramas e `date` como `DateOnly`.
class FoodLogModel {
  const FoodLogModel({
    required this.foodLogId,
    required this.foodId,
    required this.foodName,
    required this.mealType,
    required this.quantity,
    required this.date,
    required this.nutrients,
  });

  factory FoodLogModel.fromJson(Map<String, dynamic> json) {
    return FoodLogModel(
      foodLogId: json['foodLogId'] as int,
      foodId: json['foodId'] as int,
      foodName: json['foodName'] as String? ?? '',
      mealType: json['mealType'] as int,
      quantity: (json['quantity'] as num).toDouble(),
      date: AppDateUtils.parseApiDate(json['date'] as String),
      nutrients: NutrientsModel.fromJson(json['nutrients'] as Map<String, dynamic>?),
    );
  }

  final int foodLogId;
  final int foodId;
  final String foodName;
  final int mealType;
  final double quantity;
  final DateTime date;
  final NutrientsModel nutrients;

  /// `null` quando o tipo de refeição não é conhecido pelo app.
  FoodLog? toEntity() {
    final type = MealType.fromApi(mealType);
    if (type == null) {
      return null;
    }

    return FoodLog(
      id: foodLogId,
      foodId: foodId,
      foodName: foodName,
      mealType: type,
      quantity: quantity,
      date: date,
      nutrients: nutrients.toEntity(),
    );
  }
}
