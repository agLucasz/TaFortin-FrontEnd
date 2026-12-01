import '../entities/nutrition_history.dart';
import '../repositories/diet_repository.dart';

/// Consumo dos últimos [days] dias terminando em [until] (inclusive).
class GetNutritionHistoryUseCase {
  const GetNutritionHistoryUseCase(this._repository);

  final DietRepository _repository;

  Future<NutritionHistory> call({required DateTime until, required int days}) {
    final to = DateTime(until.year, until.month, until.day);
    final from = DateTime(to.year, to.month, to.day - (days - 1));
    return _repository.getHistory(from: from, to: to);
  }
}
