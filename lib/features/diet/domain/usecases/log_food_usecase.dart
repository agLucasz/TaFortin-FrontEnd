import '../entities/daily_nutrition.dart';
import '../entities/food.dart';
import '../entities/meal_type.dart';
import '../repositories/diet_repository.dart';

/// Registra no diário os alimentos consumidos em uma refeição do dia.
class LogFoodUseCase {
  const LogFoodUseCase(this._repository);

  final DietRepository _repository;

  Future<List<FoodLog>> call({
    required DateTime date,
    required MealType mealType,
    required List<FoodPortion> portions,
  }) {
    return _repository.logFoods(date: date, mealType: mealType, portions: portions);
  }
}
