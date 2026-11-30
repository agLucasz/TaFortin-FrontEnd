import 'package:equatable/equatable.dart';

/// Calorias (kcal) e macronutrientes (g) de uma porção ou de um conjunto de
/// porções. Espelha `TaFortin.Domain.ValueObjects.Nutrients`.
class Nutrients extends Equatable {
  const Nutrients({this.calories = 0, this.protein = 0, this.carbohydrates = 0, this.fat = 0});

  static const zero = Nutrients();

  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;

  Nutrients operator +(Nutrients other) => Nutrients(
    calories: calories + other.calories,
    protein: protein + other.protein,
    carbohydrates: carbohydrates + other.carbohydrates,
    fat: fat + other.fat,
  );

  Nutrients scale(double factor) => Nutrients(
    calories: calories * factor,
    protein: protein * factor,
    carbohydrates: carbohydrates * factor,
    fat: fat * factor,
  );

  static Nutrients sum(Iterable<Nutrients> items) =>
      items.fold(zero, (total, item) => total + item);

  @override
  List<Object?> get props => [calories, protein, carbohydrates, fat];
}
