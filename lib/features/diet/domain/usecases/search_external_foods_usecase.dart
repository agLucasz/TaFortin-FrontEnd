import '../entities/food.dart';
import '../repositories/diet_repository.dart';

/// Busca no Open Food Facts; a API exige ao menos 3 letras.
class SearchExternalFoodsUseCase {
  const SearchExternalFoodsUseCase(this._repository);

  static const minQueryLength = 3;

  final DietRepository _repository;

  Future<List<ExternalFood>> call(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) {
      return const [];
    }
    return _repository.searchExternalFoods(trimmed);
  }
}
