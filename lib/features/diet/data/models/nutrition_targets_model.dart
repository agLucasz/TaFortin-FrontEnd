import '../../domain/entities/nutrition_targets.dart';

/// `NutritionTargetsDto`; o `MealPlanDto` traz as metas com os mesmos campos.
class NutritionTargetsModel {
  const NutritionTargetsModel({
    required this.calorieTarget,
    required this.proteinTarget,
    required this.carbohydrateTarget,
    required this.fatTarget,
  });

  factory NutritionTargetsModel.fromJson(Map<String, dynamic> json) {
    return NutritionTargetsModel(
      calorieTarget: (json['calorieTarget'] as num).toInt(),
      proteinTarget: (json['proteinTarget'] as num).toInt(),
      carbohydrateTarget: (json['carbohydrateTarget'] as num).toInt(),
      fatTarget: (json['fatTarget'] as num).toInt(),
    );
  }

  final int calorieTarget;
  final int proteinTarget;
  final int carbohydrateTarget;
  final int fatTarget;

  NutritionTargets toEntity() => NutritionTargets(
    calories: calorieTarget,
    protein: proteinTarget,
    carbohydrates: carbohydrateTarget,
    fat: fatTarget,
  );

  static Map<String, dynamic> toJson(NutritionTargets targets) => {
    'calorieTarget': targets.calories,
    'proteinTarget': targets.protein,
    'carbohydrateTarget': targets.carbohydrates,
    'fatTarget': targets.fat,
  };
}
