import 'package:equatable/equatable.dart';

import 'food.dart';
import 'meal_plan.dart';
import 'meal_type.dart';
import 'nutrients.dart';
import 'nutrition_targets.dart';

/// Alimento registrado no diário.
class FoodLog extends Equatable {
  const FoodLog({
    required this.id,
    required this.foodId,
    required this.foodName,
    required this.mealType,
    required this.quantity,
    required this.date,
    required this.nutrients,
  });

  final int id;
  final int foodId;
  final String foodName;
  final MealType mealType;

  /// Em gramas.
  final double quantity;

  /// Só a data (sem horário nem fuso).
  final DateTime date;
  final Nutrients nutrients;

  /// Valores por 100 g derivados da porção, para recalcular ao editar a quantidade.
  Nutrients get per100g =>
      quantity <= 0 ? Nutrients.zero : nutrients.scale(Food.referenceQuantity / quantity);

  @override
  List<Object?> get props => [id, foodId, foodName, mealType, quantity, date, nutrients];
}

/// Uma refeição do dia: o que o plano prevê e o que foi registrado.
class DailyMeal extends Equatable {
  const DailyMeal({
    required this.mealType,
    this.time,
    this.plannedItems = const [],
    this.plannedNutrients = Nutrients.zero,
    this.logs = const [],
    this.consumedNutrients = Nutrients.zero,
  });

  final MealType mealType;
  final Duration? time;
  final List<MealPlanItem> plannedItems;
  final Nutrients plannedNutrients;
  final List<FoodLog> logs;
  final Nutrients consumedNutrients;

  bool get isPlanned => plannedItems.isNotEmpty;

  bool get isLogged => logs.isNotEmpty;

  /// Porções do plano, para registrar a refeição como planejada.
  List<FoodPortion> get plannedPortions => [
    for (final item in plannedItems) FoodPortion(foodId: item.foodId, quantity: item.quantity),
  ];

  @override
  List<Object?> get props => [
    mealType,
    time,
    plannedItems,
    plannedNutrients,
    logs,
    consumedNutrients,
  ];
}

/// Copo de água registrado.
class WaterLog extends Equatable {
  const WaterLog({required this.id, required this.amount});

  final int id;

  /// Em ml.
  final int amount;

  @override
  List<Object?> get props => [id, amount];
}

/// Água do dia, em ml.
class DailyWater extends Equatable {
  const DailyWater({this.consumed = 0, this.target, this.logs = const []});

  static const empty = DailyWater();

  final int consumed;

  /// Meta do plano ou a sugerida pelo peso; `null` sem plano nem perfil.
  final int? target;

  /// Do mais antigo para o mais recente.
  final List<WaterLog> logs;

  WaterLog? get lastLog => logs.lastOrNull;

  @override
  List<Object?> get props => [consumed, target, logs];
}

/// Resumo de um dia (`GET /api/foodlogs/daily`).
class DailyNutrition extends Equatable {
  const DailyNutrition({
    required this.date,
    required this.hasMealPlan,
    this.targets,
    this.consumed = Nutrients.zero,
    this.water = DailyWater.empty,
    this.meals = const [],
  });

  /// Só a data (sem horário nem fuso).
  final DateTime date;
  final bool hasMealPlan;

  /// Metas do plano ou, sem plano, as sugeridas pelo perfil; `null` sem os dois.
  final NutritionTargets? targets;
  final Nutrients consumed;
  final DailyWater water;

  /// Refeições do plano e as que só têm registros, na ordem do dia.
  final List<DailyMeal> meals;

  DailyMeal? mealOf(MealType mealType) =>
      meals.where((meal) => meal.mealType == mealType).firstOrNull;

  /// Refeições que ainda não aparecem no dia, para registrar algo fora do plano.
  List<MealType> get otherMealTypes => [
    for (final mealType in MealType.values)
      if (mealOf(mealType) == null) mealType,
  ];

  @override
  List<Object?> get props => [date, hasMealPlan, targets, consumed, water, meals];
}
