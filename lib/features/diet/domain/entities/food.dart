import 'package:equatable/equatable.dart';

import 'nutrients.dart';

/// Espelha `TaFortin.Domain.Enums.FoodSource`.
enum FoodSource {
  catalog(1),
  openFoodFacts(2),
  user(3);

  const FoodSource(this.apiValue);

  final int apiValue;

  static FoodSource fromApi(int? value) =>
      values.where((item) => item.apiValue == value).firstOrNull ?? catalog;
}

/// Medida caseira de um alimento (ex.: "1 unidade" = 50 g).
class FoodServing extends Equatable {
  const FoodServing({required this.description, required this.quantity, this.id = 0});

  final int id;
  final String description;

  /// Em gramas.
  final double quantity;

  @override
  List<Object?> get props => [id, description, quantity];
}

/// Alimento do catálogo (`/api/foods`).
class Food extends Equatable {
  const Food({
    required this.id,
    required this.name,
    required this.per100g,
    this.source = FoodSource.catalog,
    this.isCustom = false,
    this.servings = const [],
  });

  /// Os valores do catálogo são por 100 g.
  static const referenceQuantity = 100.0;

  final int id;
  final String name;
  final Nutrients per100g;
  final FoodSource source;

  /// Cadastrado pelo usuário logado (pode editar e excluir).
  final bool isCustom;

  /// Medidas caseiras, da menor para a maior.
  final List<FoodServing> servings;

  /// Nutrientes de uma porção de [quantity] gramas.
  Nutrients nutrientsFor(double quantity) => per100g.scale(quantity / referenceQuantity);

  @override
  List<Object?> get props => [id, name, per100g, source, isCustom, servings];
}

/// Produto do Open Food Facts ainda não importado.
class ExternalFood extends Equatable {
  const ExternalFood({required this.barcode, required this.name, this.brand});

  final String barcode;
  final String name;
  final String? brand;

  @override
  List<Object?> get props => [barcode, name, brand];
}

/// Porção de um alimento, em gramas.
class FoodPortion extends Equatable {
  const FoodPortion({required this.foodId, required this.quantity});

  final int foodId;
  final double quantity;

  @override
  List<Object?> get props => [foodId, quantity];
}
