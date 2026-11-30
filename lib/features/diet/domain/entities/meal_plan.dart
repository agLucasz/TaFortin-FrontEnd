import 'package:equatable/equatable.dart';

import 'meal_type.dart';
import 'nutrients.dart';
import 'nutrition_targets.dart';

/// Alimento planejado em uma refeição, com os nutrientes da porção.
class MealPlanItem extends Equatable {
  const MealPlanItem({
    required this.id,
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.nutrients,
  });

  final int id;
  final int foodId;
  final String foodName;

  /// Em gramas.
  final double quantity;
  final Nutrients nutrients;

  @override
  List<Object?> get props => [id, foodId, foodName, quantity, nutrients];
}

/// Refeição do plano (ex.: almoço às 12:30).
class PlannedMeal extends Equatable {
  const PlannedMeal({
    required this.id,
    required this.mealType,
    this.time,
    this.items = const [],
    this.nutrients = Nutrients.zero,
  });

  final int id;
  final MealType mealType;

  /// Horário desde 00:00; `null` quando não definido.
  final Duration? time;
  final List<MealPlanItem> items;
  final Nutrients nutrients;

  @override
  List<Object?> get props => [id, mealType, time, items, nutrients];
}

/// Plano alimentar (dieta) do usuário. Cada usuário tem no máximo um.
class MealPlan extends Equatable {
  const MealPlan({
    required this.id,
    required this.name,
    required this.targets,
    this.meals = const [],
    this.nutrients = Nutrients.zero,
  });

  final int id;
  final String name;
  final NutritionTargets targets;

  /// Na ordem do dia.
  final List<PlannedMeal> meals;

  /// Soma do que está planejado em todas as refeições.
  final Nutrients nutrients;

  @override
  List<Object?> get props => [id, name, targets, meals, nutrients];
}
