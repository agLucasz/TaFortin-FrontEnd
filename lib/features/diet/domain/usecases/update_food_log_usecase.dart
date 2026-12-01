import '../entities/daily_nutrition.dart';
import '../entities/meal_type.dart';
import '../repositories/diet_repository.dart';

/// Corrige a quantidade de um registro ou move-o para outra refeição.
class UpdateFoodLogUseCase {
  const UpdateFoodLogUseCase(this._repository);

  final DietRepository _repository;

  Future<FoodLog> call(FoodLog log, {double? quantity, MealType? mealType}) {
    return _repository.updateFoodLog(
      log.id,
      quantity: quantity ?? log.quantity,
      mealType: mealType ?? log.mealType,
    );
  }
}
