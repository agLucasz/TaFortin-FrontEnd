import '../entities/food.dart';
import 'import_external_food_usecase.dart';
import 'search_external_foods_usecase.dart';
import 'search_foods_usecase.dart';

/// O que o seletor de alimentos usa: o catálogo do app e, quando o alimento
/// não está nele, a busca e a importação do Open Food Facts.
class FoodSearchUseCases {
  const FoodSearchUseCases(this._searchFoods, this._searchExternalFoods, this._importExternalFood);

  final SearchFoodsUseCase _searchFoods;
  final SearchExternalFoodsUseCase _searchExternalFoods;
  final ImportExternalFoodUseCase _importExternalFood;

  Future<List<Food>> search(String query) => _searchFoods(query);

  Future<List<ExternalFood>> searchExternal(String query) => _searchExternalFoods(query);

  Future<Food> importExternal(String barcode) => _importExternalFood(barcode);
}
