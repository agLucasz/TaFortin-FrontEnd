import '../../domain/entities/food.dart';
import 'nutrients_model.dart';

/// `FoodDto` de `GET /api/foods`; valores por 100 g.
class FoodModel {
  const FoodModel({
    required this.foodId,
    required this.name,
    required this.per100g,
    required this.source,
    required this.isCustom,
    required this.servings,
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      foodId: json['foodId'] as int,
      name: json['name'] as String,
      per100g: NutrientsModel.fromJson(json),
      source: json['source'] as int?,
      isCustom: json['isCustom'] as bool? ?? false,
      servings: [
        for (final item in json['servings'] as List? ?? const [])
          FoodServingModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final int foodId;
  final String name;
  final NutrientsModel per100g;
  final int? source;
  final bool isCustom;
  final List<FoodServingModel> servings;

  Food toEntity() => Food(
    id: foodId,
    name: name,
    per100g: per100g.toEntity(),
    source: FoodSource.fromApi(source),
    isCustom: isCustom,
    servings: [for (final serving in servings) serving.toEntity()]
      ..sort((a, b) => a.quantity.compareTo(b.quantity)),
  );
}

/// `FoodServingDto`; `quantity` em gramas.
class FoodServingModel {
  const FoodServingModel({
    required this.foodServingId,
    required this.description,
    required this.quantity,
  });

  factory FoodServingModel.fromJson(Map<String, dynamic> json) {
    return FoodServingModel(
      foodServingId: json['foodServingId'] as int? ?? 0,
      description: json['description'] as String,
      quantity: (json['quantity'] as num).toDouble(),
    );
  }

  final int foodServingId;
  final String description;
  final double quantity;

  FoodServing toEntity() =>
      FoodServing(id: foodServingId, description: description, quantity: quantity);
}

/// `ExternalFoodDto` de `GET /api/foods/external`.
class ExternalFoodModel {
  const ExternalFoodModel({required this.externalId, required this.name, this.brand});

  factory ExternalFoodModel.fromJson(Map<String, dynamic> json) {
    return ExternalFoodModel(
      externalId: json['externalId'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String?,
    );
  }

  final String externalId;
  final String name;
  final String? brand;

  ExternalFood toEntity() => ExternalFood(barcode: externalId, name: name, brand: brand);
}
