import '../../domain/entities/food_draft.dart';

/// Corpo de `POST /api/foods` e `PUT /api/foods/{id}` (`CreateFoodCommand` /
/// `UpdateFoodCommand`); valores por 100 g.
class SaveFoodRequest {
  const SaveFoodRequest(this.draft);

  final FoodDraft draft;

  Map<String, dynamic> toJson() => {
    'name': draft.name.trim(),
    'calories': draft.calories,
    'protein': draft.protein,
    'carbohydrates': draft.carbohydrates,
    'fat': draft.fat,
    'servings': [
      for (final serving in draft.servings)
        {'description': serving.description.trim(), 'quantity': serving.quantity},
    ],
  };
}
