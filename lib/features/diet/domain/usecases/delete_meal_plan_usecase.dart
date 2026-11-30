import '../repositories/diet_repository.dart';

class DeleteMealPlanUseCase {
  const DeleteMealPlanUseCase(this._repository);

  final DietRepository _repository;

  Future<void> call() => _repository.deleteMealPlan();
}
