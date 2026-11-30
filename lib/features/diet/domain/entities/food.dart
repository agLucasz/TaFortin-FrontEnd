import 'package:equatable/equatable.dart';

import 'nutrients.dart';

/// Alimento do catálogo (`/api/foods`).
class Food extends Equatable {
  const Food({required this.id, required this.name, required this.per100g});

  /// Os valores do catálogo são por 100 g.
  static const referenceQuantity = 100.0;

  final int id;
  final String name;
  final Nutrients per100g;

  /// Nutrientes de uma porção de [quantity] gramas.
  Nutrients nutrientsFor(double quantity) => per100g.scale(quantity / referenceQuantity);

  @override
  List<Object?> get props => [id, name, per100g];
}

/// Porção de um alimento, em gramas.
class FoodPortion extends Equatable {
  const FoodPortion({required this.foodId, required this.quantity});

  final int foodId;
  final double quantity;

  @override
  List<Object?> get props => [foodId, quantity];
}
