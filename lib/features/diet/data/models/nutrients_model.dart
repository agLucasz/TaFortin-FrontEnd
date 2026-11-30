import '../../domain/entities/nutrients.dart';

/// `NutrientsDto`. Também lê os valores por 100 g do `FoodDto`, que usa os
/// mesmos nomes de campo.
class NutrientsModel {
  const NutrientsModel({
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
  });

  factory NutrientsModel.fromJson(Map<String, dynamic>? json) {
    double read(String key) => (json?[key] as num? ?? 0).toDouble();

    return NutrientsModel(
      calories: read('calories'),
      protein: read('protein'),
      carbohydrates: read('carbohydrates'),
      fat: read('fat'),
    );
  }

  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;

  Nutrients toEntity() =>
      Nutrients(calories: calories, protein: protein, carbohydrates: carbohydrates, fat: fat);
}
