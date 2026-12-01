import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/food.dart';
import '../../domain/entities/food_draft.dart';

class FoodEditorState extends Equatable {
  const FoodEditorState({
    this.foodId,
    this.initialDraft = const FoodDraft(),
    this.draft = const FoodDraft(),
    this.isSaving = false,
    this.savedFood,
    this.fieldErrors = const {},
    this.saveError,
  });

  /// Alimento sendo editado; `null` no cadastro.
  final int? foodId;

  /// Rascunho como foi aberto, para saber se há alterações não salvas.
  final FoodDraft initialDraft;
  final FoodDraft draft;
  final bool isSaving;

  /// Alimento devolvido pela API depois de salvar.
  final Food? savedFood;

  /// Erros dos campos, pelas chaves do `FoodEditorCubit`.
  final Map<String, String> fieldErrors;

  /// Falha ao salvar que não pertence a um campo.
  final String? saveError;

  bool get isEditing => foodId != null;

  bool get isSaved => savedFood != null;

  bool get hasUnsavedChanges => !isSaved && draft != initialDraft;

  String? fieldError(String field) => fieldErrors[field];

  FoodEditorState copyWith({
    ValueGetter<int?>? foodId,
    FoodDraft? initialDraft,
    FoodDraft? draft,
    bool? isSaving,
    ValueGetter<Food?>? savedFood,
    Map<String, String>? fieldErrors,
    ValueGetter<String?>? saveError,
  }) {
    return FoodEditorState(
      foodId: foodId == null ? this.foodId : foodId(),
      initialDraft: initialDraft ?? this.initialDraft,
      draft: draft ?? this.draft,
      isSaving: isSaving ?? this.isSaving,
      savedFood: savedFood == null ? this.savedFood : savedFood(),
      fieldErrors: fieldErrors ?? this.fieldErrors,
      saveError: saveError == null ? this.saveError : saveError(),
    );
  }

  @override
  List<Object?> get props => [
    foodId,
    initialDraft,
    draft,
    isSaving,
    savedFood,
    fieldErrors,
    saveError,
  ];
}
