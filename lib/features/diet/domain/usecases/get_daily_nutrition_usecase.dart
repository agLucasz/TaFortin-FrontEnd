import '../entities/daily_nutrition.dart';
import '../repositories/diet_repository.dart';

class GetDailyNutritionUseCase {
  const GetDailyNutritionUseCase(this._repository);

  final DietRepository _repository;

  Future<DailyNutrition> call(DateTime date) => _repository.getDailyNutrition(date);
}
