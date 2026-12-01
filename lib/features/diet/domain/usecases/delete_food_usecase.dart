import '../repositories/diet_repository.dart';

class DeleteFoodUseCase {
  const DeleteFoodUseCase(this._repository);

  final DietRepository _repository;

  Future<void> call(int foodId) => _repository.deleteFood(foodId);
}
