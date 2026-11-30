import '../entities/food.dart';
import '../repositories/diet_repository.dart';

class SearchFoodsUseCase {
  const SearchFoodsUseCase(this._repository);

  final DietRepository _repository;

  /// Vazio lista o começo do catálogo, em ordem alfabética.
  Future<List<Food>> call(String query) => _repository.searchFoods(query.trim());
}
