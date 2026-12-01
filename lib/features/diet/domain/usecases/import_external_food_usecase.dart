import '../entities/food.dart';
import '../repositories/diet_repository.dart';

/// Traz um produto do Open Food Facts para o catálogo pelo código de barras.
class ImportExternalFoodUseCase {
  const ImportExternalFoodUseCase(this._repository);

  final DietRepository _repository;

  Future<Food> call(String barcode) => _repository.importExternalFood(barcode);
}
