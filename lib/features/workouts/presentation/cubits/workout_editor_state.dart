import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../exercises/domain/entities/exercise.dart';
import '../../domain/entities/workout_draft.dart';

enum WorkoutEditorStatus { loading, ready, failure }

class WorkoutEditorState extends Equatable {
  const WorkoutEditorState({
    this.status = WorkoutEditorStatus.loading,
    this.workoutId,
    this.catalog = const [],
    this.initialDraft = const WorkoutDraft(),
    this.draft = const WorkoutDraft(),
    this.errorMessage,
    this.isSaving = false,
    this.isSaved = false,
    this.fieldErrors = const {},
    this.exercisesError,
    this.saveError,
  });

  final WorkoutEditorStatus status;

  /// Rotina sendo editada; `null` na criação.
  final int? workoutId;
  final List<Exercise> catalog;

  /// Rascunho como foi carregado, para saber se há alterações não salvas.
  final WorkoutDraft initialDraft;
  final WorkoutDraft draft;

  /// Falha ao abrir o editor.
  final String? errorMessage;
  final bool isSaving;
  final bool isSaved;

  /// Erros de `name` e `description`, da validação local ou da API.
  final Map<String, String> fieldErrors;

  /// Rotina sem exercícios (ou erro da API sobre eles).
  final String? exercisesError;

  /// Falha ao salvar que não pertence a um campo; exibida no formulário.
  final String? saveError;

  bool get isEditing => workoutId != null;

  bool get hasUnsavedChanges => !isSaved && draft != initialDraft;

  String? fieldError(String field) => fieldErrors[field];

  WorkoutExerciseDraft? exerciseByLocalId(int localId) {
    return draft.exercises.where((exercise) => exercise.localId == localId).firstOrNull;
  }

  /// Exercícios do catálogo que já estão na rotina.
  Set<int> get selectedExerciseIds => {for (final exercise in draft.exercises) exercise.exerciseId};

  WorkoutEditorState copyWith({
    WorkoutEditorStatus? status,
    ValueGetter<int?>? workoutId,
    List<Exercise>? catalog,
    WorkoutDraft? initialDraft,
    WorkoutDraft? draft,
    ValueGetter<String?>? errorMessage,
    bool? isSaving,
    bool? isSaved,
    Map<String, String>? fieldErrors,
    ValueGetter<String?>? exercisesError,
    ValueGetter<String?>? saveError,
  }) {
    return WorkoutEditorState(
      status: status ?? this.status,
      workoutId: workoutId == null ? this.workoutId : workoutId(),
      catalog: catalog ?? this.catalog,
      initialDraft: initialDraft ?? this.initialDraft,
      draft: draft ?? this.draft,
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      isSaving: isSaving ?? this.isSaving,
      isSaved: isSaved ?? this.isSaved,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      exercisesError: exercisesError == null ? this.exercisesError : exercisesError(),
      saveError: saveError == null ? this.saveError : saveError(),
    );
  }

  @override
  List<Object?> get props => [
    status,
    workoutId,
    catalog,
    initialDraft,
    draft,
    errorMessage,
    isSaving,
    isSaved,
    fieldErrors,
    exercisesError,
    saveError,
  ];
}
