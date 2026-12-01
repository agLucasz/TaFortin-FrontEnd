import 'package:equatable/equatable.dart';

/// Metas diárias: calorias em kcal, macronutrientes em gramas e água em ml.
class NutritionTargets extends Equatable {
  const NutritionTargets({
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    this.water,
  });

  /// Ponto de partida do editor quando não há perfil para sugerir metas.
  static const fallback = NutritionTargets(
    calories: 2000,
    protein: 120,
    carbohydrates: 230,
    fat: 65,
  );

  // Limites aceitos pela API (`MealPlanCommandValidatorBase`).
  static const minCalories = 800;
  static const maxCalories = 10000;
  static const maxProtein = 1000;
  static const maxCarbohydrates = 2000;
  static const maxFat = 1000;
  static const minWater = 500;
  static const maxWater = 10000;

  final int calories;
  final int protein;
  final int carbohydrates;
  final int fat;

  /// `null` no plano: usa a sugerida pelo peso.
  final int? water;

  NutritionTargets copyWith({
    int? calories,
    int? protein,
    int? carbohydrates,
    int? fat,
    int? Function()? water,
  }) {
    return NutritionTargets(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbohydrates: carbohydrates ?? this.carbohydrates,
      fat: fat ?? this.fat,
      water: water == null ? this.water : water(),
    );
  }

  @override
  List<Object?> get props => [calories, protein, carbohydrates, fat, water];
}
