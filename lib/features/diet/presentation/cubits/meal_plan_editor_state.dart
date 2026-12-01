import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/meal_plan_draft.dart';
import '../../domain/entities/nutrition_targets.dart';

enum MealPlanEditorStatus { loading, ready, failure }

class MealPlanEditorState extends Equatable {
  const MealPlanEditorState({
    this.status = MealPlanEditorStatus.loading,
    this.isEditing = false,
    this.suggestedTargets,
    this.initialDraft = const MealPlanDraft(),
    this.draft = const MealPlanDraft(),
    this.errorMessage,
    this.isSaving = false,
    this.isSaved = false,
    this.fieldErrors = const {},
    this.mealsError,
    this.saveError,
    this.isGenerating = false,
    this.generateError,
  });

  final MealPlanEditorStatus status;

  /// `true` quando o usuário já tem um plano (salvar atualiza em vez de criar).
  final bool isEditing;

  /// Metas calculadas pelo perfil; `null` enquanto o cadastro não existir.
  final NutritionTargets? suggestedTargets;

  /// Rascunho como foi carregado, para saber se há alterações não salvas.
  final MealPlanDraft initialDraft;
  final MealPlanDraft draft;

  /// Falha ao abrir o editor.
  final String? errorMessage;
  final bool isSaving;
  final bool isSaved;

  /// Erros do nome e das metas, da validação local ou da API, pelas chaves
  /// do `MealPlanEditorCubit`.
  final Map<String, String> fieldErrors;

  /// Plano sem refeições, refeição sem alimentos ou erro da API sobre elas.
  final String? mealsError;

  /// Falha ao salvar que não pertence a um campo; exibida no formulário.
  final String? saveError;

  /// A IA está montando o plano.
  final bool isGenerating;

  /// Falha ao gerar o plano (inclusive a falta do plano Premium).
  final String? generateError;

  bool get hasUnsavedChanges => !isSaved && draft != initialDraft;

  /// A sugestão existe e é diferente das metas atuais.
  bool get canApplySuggestion =>
      suggestedTargets != null &&
      suggestedTargets!.copyWith(water: () => null) != draft.targets.copyWith(water: () => null);

  String? fieldError(String field) => fieldErrors[field];

  MealPlanEditorState copyWith({
    MealPlanEditorStatus? status,
    bool? isEditing,
    ValueGetter<NutritionTargets?>? suggestedTargets,
    MealPlanDraft? initialDraft,
    MealPlanDraft? draft,
    ValueGetter<String?>? errorMessage,
    bool? isSaving,
    bool? isSaved,
    Map<String, String>? fieldErrors,
    ValueGetter<String?>? mealsError,
    ValueGetter<String?>? saveError,
    bool? isGenerating,
    ValueGetter<String?>? generateError,
  }) {
    return MealPlanEditorState(
      status: status ?? this.status,
      isEditing: isEditing ?? this.isEditing,
      suggestedTargets: suggestedTargets == null ? this.suggestedTargets : suggestedTargets(),
      initialDraft: initialDraft ?? this.initialDraft,
      draft: draft ?? this.draft,
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      isSaving: isSaving ?? this.isSaving,
      isSaved: isSaved ?? this.isSaved,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      mealsError: mealsError == null ? this.mealsError : mealsError(),
      saveError: saveError == null ? this.saveError : saveError(),
      isGenerating: isGenerating ?? this.isGenerating,
      generateError: generateError == null ? this.generateError : generateError(),
    );
  }

  @override
  List<Object?> get props => [
    status,
    isEditing,
    suggestedTargets,
    initialDraft,
    draft,
    errorMessage,
    isSaving,
    isSaved,
    fieldErrors,
    mealsError,
    saveError,
    isGenerating,
    generateError,
  ];
}
