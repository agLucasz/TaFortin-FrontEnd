import 'package:equatable/equatable.dart';

import 'food.dart';
import 'meal_plan.dart';
import 'meal_type.dart';
import 'nutrients.dart';
import 'nutrition_targets.dart';

/// Alimento sendo planejado em uma refeição no editor.
class MealItemDraft extends Equatable {
  const MealItemDraft({
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.per100g,
  });

  factory MealItemDraft.fromFood(Food food, double quantity) {
    return MealItemDraft(
      foodId: food.id,
      foodName: food.name,
      quantity: quantity,
      per100g: food.per100g,
    );
  }

  /// A API devolve os nutrientes da porção; o valor por 100 g é derivado
  /// deles para recalcular quando a quantidade muda.
  factory MealItemDraft.fromItem(MealPlanItem item) {
    return MealItemDraft(
      foodId: item.foodId,
      foodName: item.foodName,
      quantity: item.quantity,
      per100g: item.quantity <= 0
          ? Nutrients.zero
          : item.nutrients.scale(Food.referenceQuantity / item.quantity),
    );
  }

  // Limite aceito pela API (`FoodQuantityRules`).
  static const maxQuantity = 5000.0;
  static const defaultQuantity = 100.0;

  final int foodId;
  final String foodName;

  /// Em gramas.
  final double quantity;
  final Nutrients per100g;

  Nutrients get nutrients => per100g.scale(quantity / Food.referenceQuantity);

  MealItemDraft withQuantity(double quantity) {
    return MealItemDraft(
      foodId: foodId,
      foodName: foodName,
      quantity: quantity.clamp(0, maxQuantity).toDouble(),
      per100g: per100g,
    );
  }

  @override
  List<Object?> get props => [foodId, foodName, quantity, per100g];
}

/// Refeição sendo montada no editor.
class MealDraft extends Equatable {
  const MealDraft({required this.mealType, this.time, this.items = const []});

  final MealType mealType;

  /// Horário desde 00:00; `null` quando não definido.
  final Duration? time;

  /// A API exige ao menos um alimento por refeição.
  final List<MealItemDraft> items;

  Nutrients get nutrients => Nutrients.sum(items.map((item) => item.nutrients));

  MealDraft copyWith({Duration? Function()? time, List<MealItemDraft>? items}) {
    return MealDraft(
      mealType: mealType,
      time: time == null ? this.time : time(),
      items: items == null ? this.items : List.unmodifiable(items),
    );
  }

  @override
  List<Object?> get props => [mealType, time, items];
}

/// Plano alimentar sendo criado ou editado. As refeições ficam sempre na
/// ordem do dia.
class MealPlanDraft extends Equatable {
  const MealPlanDraft({
    this.name = defaultName,
    this.targets = NutritionTargets.fallback,
    this.meals = const [],
  });

  factory MealPlanDraft.fromPlan(MealPlan plan) {
    return MealPlanDraft(
      name: plan.name,
      targets: plan.targets,
      meals: [
        for (final meal in plan.meals)
          MealDraft(
            mealType: meal.mealType,
            time: meal.time,
            items: [for (final item in meal.items) MealItemDraft.fromItem(item)],
          ),
      ],
    );
  }

  static const defaultName = 'Minha dieta';

  final String name;
  final NutritionTargets targets;
  final List<MealDraft> meals;

  Nutrients get nutrients => Nutrients.sum(meals.map((meal) => meal.nutrients));

  int get itemCount => meals.fold(0, (total, meal) => total + meal.items.length);

  /// Refeições que ainda podem ser adicionadas (uma de cada tipo).
  List<MealType> get availableMealTypes => [
    for (final mealType in MealType.values)
      if (!meals.any((meal) => meal.mealType == mealType)) mealType,
  ];

  MealDraft? mealOf(MealType mealType) =>
      meals.where((meal) => meal.mealType == mealType).firstOrNull;

  MealPlanDraft copyWith({String? name, NutritionTargets? targets, List<MealDraft>? meals}) {
    return MealPlanDraft(
      name: name ?? this.name,
      targets: targets ?? this.targets,
      meals: meals == null
          ? this.meals
          : List.unmodifiable(
              [...meals]..sort((a, b) => a.mealType.index.compareTo(b.mealType.index)),
            ),
    );
  }

  @override
  List<Object?> get props => [name, targets, meals];
}
