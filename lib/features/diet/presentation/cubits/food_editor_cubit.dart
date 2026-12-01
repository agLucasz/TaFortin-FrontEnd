import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/food_draft.dart';
import '../../domain/entities/meal_plan_draft.dart';
import '../../domain/usecases/save_food_usecase.dart';
import 'food_editor_state.dart';

/// Cadastro e edição de um alimento do usuário (valores por 100 g e medidas
/// caseiras). Ao salvar, a tela fecha devolvendo o alimento.
class FoodEditorCubit extends Cubit<FoodEditorState> {
  FoodEditorCubit(this._saveFood) : super(const FoodEditorState());

  // Chaves dos campos, iguais às da API em minúsculas.
  static const nameField = 'name';
  static const caloriesField = 'calories';
  static const proteinField = 'protein';
  static const carbohydratesField = 'carbohydrates';
  static const fatField = 'fat';

  /// Soma de proteína, carboidratos e gorduras acima de 100 g.
  static const nutrientsField = 'nutrients';
  static const servingsField = 'servings';

  static const nameMaximumLength = 120;
  static const servingDescriptionMaximumLength = 60;

  final SaveFoodUseCase _saveFood;

  int _nextServingId = 0;

  /// Abre o editor vazio ou com o alimento a editar.
  void start({Food? food}) {
    final draft = food == null ? const FoodDraft() : FoodDraft.fromFood(food);
    _nextServingId = draft.servings.length;
    emit(FoodEditorState(foodId: food?.id, initialDraft: draft, draft: draft));
  }

  void nameChanged(String name) {
    _update(state.draft.copyWith(name: name), clear: nameField);
  }

  /// Atualiza um valor por 100 g a partir do texto digitado (vazio vale zero).
  void nutrientChanged(String field, String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.')) ?? 0;
    final draft = state.draft;

    final updated = switch (field) {
      caloriesField => draft.copyWith(calories: value),
      proteinField => draft.copyWith(protein: value),
      carbohydratesField => draft.copyWith(carbohydrates: value),
      fatField => draft.copyWith(fat: value),
      _ => draft,
    };

    _update(updated, clear: field, alsoClear: nutrientsField);
  }

  void addServing() {
    if (state.draft.servings.length >= FoodDraft.maxServings) {
      return;
    }
    _update(
      state.draft.copyWith(
        servings: [
          ...state.draft.servings,
          FoodServingDraft(localId: _nextServingId++),
        ],
      ),
      clear: servingsField,
    );
  }

  void servingChanged(int index, {String? description, String? quantity}) {
    final servings = [...state.draft.servings];
    if (index < 0 || index >= servings.length) {
      return;
    }

    servings[index] = servings[index].copyWith(
      description: description,
      quantity: quantity == null
          ? null
          : double.tryParse(quantity.trim().replaceAll(',', '.')) ?? 0,
    );
    _update(state.draft.copyWith(servings: servings), clear: servingsField);
  }

  void removeServing(int index) {
    final servings = [...state.draft.servings];
    if (index < 0 || index >= servings.length) {
      return;
    }

    servings.removeAt(index);
    _update(state.draft.copyWith(servings: servings), clear: servingsField);
  }

  Future<void> save() async {
    if (state.isSaving) {
      return;
    }

    final fieldErrors = _validate(state.draft);
    if (fieldErrors.isNotEmpty) {
      emit(state.copyWith(fieldErrors: fieldErrors, saveError: () => null));
      return;
    }

    emit(state.copyWith(isSaving: true, fieldErrors: const {}, saveError: () => null));

    try {
      final food = await _saveFood(state.draft, foodId: state.foodId);
      emit(state.copyWith(isSaving: false, savedFood: () => food));
    } on ValidationException catch (exception) {
      final fieldErrors = <String, String>{};
      final otherErrors = <String>[];

      for (final MapEntry(:key, :value) in exception.errors.entries) {
        final field = key.toLowerCase();
        if (field.startsWith(servingsField)) {
          fieldErrors[servingsField] = value.join('\n');
        } else if (const {
          nameField,
          caloriesField,
          proteinField,
          carbohydratesField,
          fatField,
          nutrientsField,
        }.contains(field)) {
          fieldErrors[field] = value.join('\n');
        } else {
          otherErrors.addAll(value);
        }
      }

      emit(
        state.copyWith(
          isSaving: false,
          fieldErrors: fieldErrors,
          saveError: () => fieldErrors.isEmpty && otherErrors.isEmpty
              ? exception.message
              : (otherErrors.isEmpty ? null : otherErrors.toSet().join('\n')),
        ),
      );
    } on AppException catch (exception) {
      emit(state.copyWith(isSaving: false, saveError: () => exception.message));
    } on Object {
      emit(
        state.copyWith(
          isSaving: false,
          saveError: () => 'Ocorreu um erro inesperado. Tente novamente.',
        ),
      );
    }
  }

  /// Mesmas regras do `FoodCommandValidatorBase` da API.
  static Map<String, String> _validate(FoodDraft draft) {
    final errors = <String, String>{};
    final name = draft.name.trim();

    if (name.isEmpty) {
      errors[nameField] = 'Dê um nome para o alimento.';
    } else if (name.length > nameMaximumLength) {
      errors[nameField] = 'O nome deve conter no máximo $nameMaximumLength caracteres.';
    }

    if (draft.calories < 0 || draft.calories > FoodDraft.maxCalories) {
      errors[caloriesField] = 'Entre 0 e ${FoodDraft.maxCalories.toInt()} kcal.';
    }

    for (final (field, value) in [
      (proteinField, draft.protein),
      (carbohydratesField, draft.carbohydrates),
      (fatField, draft.fat),
    ]) {
      if (value < 0 || value > FoodDraft.maxMacro) {
        errors[field] = 'Entre 0 e ${FoodDraft.maxMacro.toInt()} g.';
      }
    }

    if (draft.protein + draft.carbohydrates + draft.fat > FoodDraft.maxMacro) {
      errors[nutrientsField] = 'Proteína, carboidratos e gorduras passam de 100 g em 100 g.';
    }

    for (final serving in draft.servings) {
      final description = serving.description.trim();
      final isEmpty = description.isEmpty && serving.quantity <= 0;
      if (isEmpty) {
        continue;
      }
      if (description.isEmpty) {
        errors[servingsField] = 'Descreva cada medida (ex.: 1 fatia).';
      } else if (description.length > servingDescriptionMaximumLength) {
        errors[servingsField] =
            'A medida deve ter no máximo $servingDescriptionMaximumLength caracteres.';
      } else if (serving.quantity <= 0 || serving.quantity > MealItemDraft.maxQuantity) {
        errors[servingsField] = 'Informe quantos gramas tem "$description".';
      }
    }

    return errors;
  }

  void _update(FoodDraft draft, {required String clear, String? alsoClear}) {
    emit(
      state.copyWith(
        draft: draft,
        fieldErrors: Map.of(state.fieldErrors)
          ..remove(clear)
          ..remove(alsoClear),
      ),
    );
  }
}
