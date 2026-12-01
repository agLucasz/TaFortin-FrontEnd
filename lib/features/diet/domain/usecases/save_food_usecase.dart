import '../entities/food.dart';
import '../entities/food_draft.dart';
import '../repositories/diet_repository.dart';

/// Cria o alimento do usuário, ou atualiza o existente quando [foodId] é informado.
class SaveFoodUseCase {
  const SaveFoodUseCase(this._repository);

  final DietRepository _repository;

  Future<Food> call(FoodDraft draft, {int? foodId}) {
    final normalized = draft.copyWith(
      name: draft.name.trim(),
      servings: [
        for (final serving in draft.servings)
          if (serving.description.trim().isNotEmpty || serving.quantity > 0)
            serving.copyWith(description: serving.description.trim()),
      ],
    );

    return foodId == null
        ? _repository.createFood(normalized)
        : _repository.updateFood(foodId, normalized);
  }
}
