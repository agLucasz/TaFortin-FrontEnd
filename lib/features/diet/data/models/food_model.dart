import '../../domain/entities/food.dart';
import 'nutrients_model.dart';

/// `FoodDto` de `GET /api/foods`; valores por 100 g.
class FoodModel {
  const FoodModel({required this.foodId, required this.name, required this.per100g});

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      foodId: json['foodId'] as int,
      name: json['name'] as String,
      per100g: NutrientsModel.fromJson(json),
    );
  }

  final int foodId;
  final String name;
  final NutrientsModel per100g;

  Food toEntity() => Food(id: foodId, name: name, per100g: per100g.toEntity());
}
