import '../../domain/entities/nutrition_targets.dart';

/// `NutritionTargetsDto`; o `MealPlanDto` traz as metas com os mesmos campos.
class NutritionTargetsModel {
  const NutritionTargetsModel({
    required this.calorieTarget,
    required this.proteinTarget,
    required this.carbohydrateTarget,
    required this.fatTarget,
    this.waterTarget,
  });

  factory NutritionTargetsModel.fromJson(Map<String, dynamic> json) {
    return NutritionTargetsModel(
      calorieTarget: (json['calorieTarget'] as num).toInt(),
      proteinTarget: (json['proteinTarget'] as num).toInt(),
      carbohydrateTarget: (json['carbohydrateTarget'] as num).toInt(),
      fatTarget: (json['fatTarget'] as num).toInt(),
      waterTarget: (json['waterTarget'] as num?)?.toInt(),
    );
  }

  final int calorieTarget;
  final int proteinTarget;
  final int carbohydrateTarget;
  final int fatTarget;
  final int? waterTarget;

  NutritionTargets toEntity() => NutritionTargets(
    calories: calorieTarget,
    protein: proteinTarget,
    carbohydrates: carbohydrateTarget,
    fat: fatTarget,
    water: waterTarget,
  );

  static Map<String, dynamic> toJson(NutritionTargets targets) => {
    'calorieTarget': targets.calories,
    'proteinTarget': targets.protein,
    'carbohydrateTarget': targets.carbohydrates,
    'fatTarget': targets.fat,
    'waterTarget': targets.water,
  };
}
