import '../repositories/diet_repository.dart';

class DeleteFoodLogUseCase {
  const DeleteFoodLogUseCase(this._repository);

  final DietRepository _repository;

  Future<void> call(int foodLogId) => _repository.deleteFoodLog(foodLogId);
}
