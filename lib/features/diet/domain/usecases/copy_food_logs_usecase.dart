import '../entities/daily_nutrition.dart';
import '../entities/meal_type.dart';
import '../repositories/diet_repository.dart';

/// Repete em [to] o que foi comido em [from]; só [mealType] quando informado.
class CopyFoodLogsUseCase {
  const CopyFoodLogsUseCase(this._repository);

  final DietRepository _repository;

  Future<List<FoodLog>> call({required DateTime from, required DateTime to, MealType? mealType}) {
    return _repository.copyFoodLogs(from: from, to: to, mealType: mealType);
  }
}
