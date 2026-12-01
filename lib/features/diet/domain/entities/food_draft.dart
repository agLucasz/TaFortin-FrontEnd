import 'package:equatable/equatable.dart';

import 'food.dart';

/// Medida caseira sendo cadastrada (ex.: "1 fatia" = 40 g).
class FoodServingDraft extends Equatable {
  const FoodServingDraft({this.localId = 0, this.description = '', this.quantity = 0});

  /// Identifica a linha na tela (ex.: ao remover uma do meio); não vai para a
  /// API nem conta como alteração.
  final int localId;
  final String description;

  /// Em gramas.
  final double quantity;

  FoodServingDraft copyWith({String? description, double? quantity}) {
    return FoodServingDraft(
      localId: localId,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [description, quantity];
}

/// Alimento do usuário sendo criado ou editado; valores por 100 g.
class FoodDraft extends Equatable {
  const FoodDraft({
    this.name = '',
    this.calories = 0,
    this.protein = 0,
    this.carbohydrates = 0,
    this.fat = 0,
    this.servings = const [],
  });

  factory FoodDraft.fromFood(Food food) {
    return FoodDraft(
      name: food.name,
      calories: food.per100g.calories,
      protein: food.per100g.protein,
      carbohydrates: food.per100g.carbohydrates,
      fat: food.per100g.fat,
      servings: [
        for (final (index, serving) in food.servings.indexed)
          FoodServingDraft(
            localId: index,
            description: serving.description,
            quantity: serving.quantity,
          ),
      ],
    );
  }

  // Limites aceitos pela API (`FoodCommandValidatorBase`).
  static const maxCalories = 900.0;
  static const maxMacro = 100.0;
  static const maxServings = 10;

  final String name;
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;
  final List<FoodServingDraft> servings;

  FoodDraft copyWith({
    String? name,
    double? calories,
    double? protein,
    double? carbohydrates,
    double? fat,
    List<FoodServingDraft>? servings,
  }) {
    return FoodDraft(
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbohydrates: carbohydrates ?? this.carbohydrates,
      fat: fat ?? this.fat,
      servings: servings == null ? this.servings : List.unmodifiable(servings),
    );
  }

  @override
  List<Object?> get props => [name, calories, protein, carbohydrates, fat, servings];
}
