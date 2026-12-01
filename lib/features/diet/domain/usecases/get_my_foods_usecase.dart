import '../entities/food.dart';
import '../repositories/diet_repository.dart';

/// Alimentos cadastrados pelo usuário, em ordem alfabética.
class GetMyFoodsUseCase {
  const GetMyFoodsUseCase(this._repository);

  final DietRepository _repository;

  Future<List<Food>> call() => _repository.searchFoods('', onlyMine: true);
}
