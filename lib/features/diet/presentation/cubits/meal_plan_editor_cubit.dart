import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/validators/validators.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/meal_plan_draft.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/nutrition_targets.dart';
import '../../domain/usecases/food_search_usecases.dart';
import '../../domain/usecases/generate_meal_plan_usecase.dart';
import '../../domain/usecases/get_meal_plan_editor_data_usecase.dart';
import '../../domain/usecases/save_meal_plan_usecase.dart';
import 'meal_plan_editor_state.dart';

/// Criação e edição do plano alimentar: nome, metas diárias e as refeições
/// com os alimentos de cada uma. Assinantes Premium podem pedir uma sugestão
/// de plano à IA, que abre no editor para revisão.
class MealPlanEditorCubit extends Cubit<MealPlanEditorState> {
  MealPlanEditorCubit(this._getData, this._saveMealPlan, this.foodSearch, this._generateMealPlan)
    : super(const MealPlanEditorState());

  // Chaves dos campos, iguais às da API em minúsculas (`CalorieTarget`).
  static const nameField = 'name';
  static const caloriesField = 'calorietarget';
  static const proteinField = 'proteintarget';
  static const carbohydratesField = 'carbohydratetarget';
  static const fatField = 'fattarget';
  static const waterField = 'watertarget';

  static const _targetFields = {
    caloriesField,
    proteinField,
    carbohydratesField,
    fatField,
    waterField,
  };

  static const premiumMessage =
      'Gerar o plano com IA é um recurso Premium. Assine para receber sugestões de cardápio.';

  static const _loadErrorMessage = 'Não foi possível abrir o plano alimentar.';

  final GetMealPlanEditorDataUseCase _getData;
  final SaveMealPlanUseCase _saveMealPlan;
  final GenerateMealPlanUseCase _generateMealPlan;

  /// Catálogo e Open Food Facts, para o seletor de alimentos.
  final FoodSearchUseCases foodSearch;

  Future<void> load() async {
    emit(state.copyWith(status: MealPlanEditorStatus.loading, errorMessage: () => null));

    try {
      final data = await _getData();
      emit(
        state.copyWith(
          status: MealPlanEditorStatus.ready,
          isEditing: data.isEditing,
          suggestedTargets: () => data.suggestedTargets,
          initialDraft: data.draft,
          draft: data.draft,
        ),
      );
    } on AppException catch (exception) {
      emit(
        state.copyWith(status: MealPlanEditorStatus.failure, errorMessage: () => exception.message),
      );
    } on Object {
      emit(
        state.copyWith(status: MealPlanEditorStatus.failure, errorMessage: () => _loadErrorMessage),
      );
    }
  }

  Future<void> retry() => load();

  void nameChanged(String name) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(name: name),
        fieldErrors: Map.of(state.fieldErrors)..remove(nameField),
      ),
    );
  }

  /// Atualiza uma meta a partir do texto digitado (vazio vale zero; na água,
  /// vazio usa a meta sugerida pelo peso).
  void targetChanged(String field, String text) {
    final parsed = int.tryParse(text.trim());
    final value = parsed ?? 0;
    final targets = state.draft.targets;

    final updated = switch (field) {
      caloriesField => targets.copyWith(calories: value),
      proteinField => targets.copyWith(protein: value),
      carbohydratesField => targets.copyWith(carbohydrates: value),
      fatField => targets.copyWith(fat: value),
      waterField => targets.copyWith(water: () => parsed),
      _ => targets,
    };

    emit(
      state.copyWith(
        draft: state.draft.copyWith(targets: updated),
        fieldErrors: Map.of(state.fieldErrors)..remove(field),
      ),
    );
  }

  /// Troca as metas pelas sugeridas pelo perfil.
  void applySuggestedTargets() {
    final suggested = state.suggestedTargets;
    if (suggested == null) {
      return;
    }

    emit(
      state.copyWith(
        draft: state.draft.copyWith(targets: suggested),
        fieldErrors: Map.of(state.fieldErrors)
          ..removeWhere((key, _) => _targetFields.contains(key)),
      ),
    );
  }

  /// Adiciona a refeição (vazia, no horário sugerido) na posição do dia.
  void addMeal(MealType mealType) {
    if (state.draft.mealOf(mealType) != null) {
      return;
    }

    _updateMeals([
      ...state.draft.meals,
      MealDraft(mealType: mealType, time: mealType.defaultTime),
    ], clearMealsError: true);
  }

  void removeMeal(MealType mealType) {
    _updateMeals([
      for (final meal in state.draft.meals)
        if (meal.mealType != mealType) meal,
    ]);
  }

  void setMealTime(MealType mealType, Duration? time) {
    _updateMeal(mealType, (meal) => meal.copyWith(time: () => time));
  }

  /// Adiciona o alimento à refeição; se ele já estiver nela, soma a porção.
  void addFood(MealType mealType, Food food, double quantity) {
    _updateMeal(mealType, (meal) {
      final index = meal.items.indexWhere((item) => item.foodId == food.id);
      if (index < 0) {
        return meal.copyWith(items: [...meal.items, MealItemDraft.fromFood(food, quantity)]);
      }

      final current = meal.items[index];
      return meal.copyWith(
        items: [...meal.items]..[index] = current.withQuantity(current.quantity + quantity),
      );
    }, clearMealsError: true);
  }

  void updateItemQuantity(MealType mealType, int index, double quantity) {
    _updateMeal(mealType, (meal) {
      if (index < 0 || index >= meal.items.length || quantity <= 0) {
        return meal;
      }
      return meal.copyWith(
        items: [...meal.items]..[index] = meal.items[index].withQuantity(quantity),
      );
    });
  }

  void removeItem(MealType mealType, int index) {
    _updateMeal(mealType, (meal) {
      if (index < 0 || index >= meal.items.length) {
        return meal;
      }
      return meal.copyWith(items: [...meal.items]..removeAt(index));
    });
  }

  /// Pede à IA um plano com as metas atuais e as refeições escolhidas. O
  /// resultado substitui as refeições do rascunho (nada é salvo até o usuário
  /// tocar em salvar). Devolve `true` se deu certo.
  Future<bool> generate({required List<MealType> mealTypes, String? preferences}) async {
    if (state.isGenerating || state.isSaving || state.status != MealPlanEditorStatus.ready) {
      return false;
    }

    emit(state.copyWith(isGenerating: true, generateError: () => null, saveError: () => null));

    try {
      final plan = await _generateMealPlan(
        targets: state.draft.targets,
        mealTypes: mealTypes,
        preferences: preferences,
      );
      emit(
        state.copyWith(
          isGenerating: false,
          draft: _withGeneratedMeals(plan),
          mealsError: () => null,
        ),
      );
      return true;
    } on ForbiddenException {
      emit(state.copyWith(isGenerating: false, generateError: () => premiumMessage));
      return false;
    } on AppException catch (exception) {
      emit(state.copyWith(isGenerating: false, generateError: () => exception.message));
      return false;
    } on Object {
      emit(
        state.copyWith(
          isGenerating: false,
          generateError: () => 'Não foi possível gerar o plano agora. Tente novamente.',
        ),
      );
      return false;
    }
  }

  /// Mantém nome e metas digitados; num plano novo ainda com o nome padrão,
  /// usa o nome sugerido pela IA.
  MealPlanDraft _withGeneratedMeals(MealPlan plan) {
    final generated = MealPlanDraft.fromPlan(plan);
    final keepName = state.isEditing || state.draft.name.trim() != MealPlanDraft.defaultName;

    return state.draft.copyWith(name: keepName ? null : generated.name, meals: generated.meals);
  }

  Future<void> save() async {
    if (state.isSaving || state.status != MealPlanEditorStatus.ready) {
      return;
    }

    final draft = state.draft;
    final fieldErrors = {nameField: ?_nameError(draft.name), ..._targetErrors(draft.targets)};
    final mealsError = _mealsError(draft);

    if (fieldErrors.isNotEmpty || mealsError != null) {
      emit(
        state.copyWith(
          fieldErrors: fieldErrors,
          mealsError: () => mealsError,
          saveError: () => null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSaving: true,
        fieldErrors: const {},
        mealsError: () => null,
        saveError: () => null,
      ),
    );

    try {
      await _saveMealPlan(draft, isEditing: state.isEditing);
      emit(state.copyWith(isSaving: false, isSaved: true));
    } on ValidationException catch (exception) {
      _emitValidationErrors(exception);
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

  static String? _nameError(String name) {
    final value = name.trim();
    if (value.isEmpty) {
      return 'Dê um nome para o plano.';
    }
    if (value.length > Validators.nameMaximumLength) {
      return 'O nome deve conter no máximo ${Validators.nameMaximumLength} caracteres.';
    }
    return null;
  }

  /// Mesmos limites do `MealPlanCommandValidatorBase` da API.
  static Map<String, String> _targetErrors(NutritionTargets targets) {
    String? outOfRange(int value, int min, int max, String message) =>
        value < min || value > max ? message : null;

    return {
      caloriesField: ?outOfRange(
        targets.calories,
        NutritionTargets.minCalories,
        NutritionTargets.maxCalories,
        'Entre ${NutritionTargets.minCalories} e ${NutritionTargets.maxCalories} kcal.',
      ),
      proteinField: ?outOfRange(
        targets.protein,
        0,
        NutritionTargets.maxProtein,
        'Até ${NutritionTargets.maxProtein} g.',
      ),
      carbohydratesField: ?outOfRange(
        targets.carbohydrates,
        0,
        NutritionTargets.maxCarbohydrates,
        'Até ${NutritionTargets.maxCarbohydrates} g.',
      ),
      fatField: ?outOfRange(
        targets.fat,
        0,
        NutritionTargets.maxFat,
        'Até ${NutritionTargets.maxFat} g.',
      ),
      if (targets.water case final water?)
        waterField: ?outOfRange(
          water,
          NutritionTargets.minWater,
          NutritionTargets.maxWater,
          'Entre ${NutritionTargets.minWater} e ${NutritionTargets.maxWater} ml.',
        ),
    };
  }

  static String? _mealsError(MealPlanDraft draft) {
    if (draft.meals.isEmpty) {
      return 'Adicione ao menos uma refeição ao plano.';
    }

    final emptyMeal = draft.meals.where((meal) => meal.items.isEmpty).firstOrNull;
    return emptyMeal == null
        ? null
        : 'Adicione ao menos um alimento em "${emptyMeal.mealType.label}" ou remova a refeição.';
  }

  /// Erros do nome e das metas vão para os campos; os de refeições (como
  /// `Meals[0].Items[0].Quantity`) aparecem junto da lista de refeições.
  void _emitValidationErrors(ValidationException exception) {
    final fieldErrors = <String, String>{};
    final mealErrors = <String>[];
    final otherErrors = <String>[];

    for (final MapEntry(:key, :value) in exception.errors.entries) {
      final field = key.toLowerCase();
      if (field == nameField || _targetFields.contains(field)) {
        fieldErrors[field] = value.join('\n');
      } else if (field.startsWith('meals')) {
        mealErrors.addAll(value);
      } else {
        otherErrors.addAll(value);
      }
    }

    final hasAnyError = fieldErrors.isNotEmpty || mealErrors.isNotEmpty || otherErrors.isNotEmpty;

    emit(
      state.copyWith(
        isSaving: false,
        fieldErrors: fieldErrors,
        mealsError: () => mealErrors.isEmpty ? null : mealErrors.toSet().join('\n'),
        saveError: () => hasAnyError
            ? (otherErrors.isEmpty ? null : otherErrors.toSet().join('\n'))
            : exception.message,
      ),
    );
  }

  void _updateMeals(List<MealDraft> meals, {bool clearMealsError = false}) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(meals: meals),
        mealsError: clearMealsError ? () => null : null,
      ),
    );
  }

  void _updateMeal(
    MealType mealType,
    MealDraft Function(MealDraft meal) update, {
    bool clearMealsError = false,
  }) {
    _updateMeals([
      for (final meal in state.draft.meals) meal.mealType == mealType ? update(meal) : meal,
    ], clearMealsError: clearMealsError);
  }
}
