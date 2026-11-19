import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/validators/validators.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../domain/entities/workout_draft.dart';
import '../../domain/usecases/get_workout_editor_data_usecase.dart';
import '../../domain/usecases/save_workout_usecase.dart';
import 'workout_editor_state.dart';

/// Criação e edição de rotina: nome, descrição, exercícios (em ordem) e as
/// séries planejadas de cada um.
class WorkoutEditorCubit extends Cubit<WorkoutEditorState> {
  WorkoutEditorCubit(this._getData, this._saveWorkout) : super(const WorkoutEditorState());

  static const nameField = 'name';
  static const descriptionField = 'description';

  static const _loadErrorMessage = 'Não foi possível abrir o editor de rotina.';

  final GetWorkoutEditorDataUseCase _getData;
  final SaveWorkoutUseCase _saveWorkout;

  int? _workoutId;
  int _nextLocalId = 0;

  Future<void> load({int? workoutId}) async {
    _workoutId = workoutId;
    emit(state.copyWith(status: WorkoutEditorStatus.loading, errorMessage: () => null));

    try {
      final data = await _getData(workoutId: workoutId);
      _nextLocalId = data.draft.exercises.length;
      emit(
        state.copyWith(
          status: WorkoutEditorStatus.ready,
          workoutId: () => workoutId,
          catalog: data.catalog,
          initialDraft: data.draft,
          draft: data.draft,
        ),
      );
    } on AppException catch (exception) {
      emit(
        state.copyWith(status: WorkoutEditorStatus.failure, errorMessage: () => exception.message),
      );
    } on Object {
      emit(
        state.copyWith(status: WorkoutEditorStatus.failure, errorMessage: () => _loadErrorMessage),
      );
    }
  }

  Future<void> retry() => load(workoutId: _workoutId);

  void nameChanged(String name) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(name: name),
        fieldErrors: Map.of(state.fieldErrors)..remove(nameField),
      ),
    );
  }

  void descriptionChanged(String description) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(description: description),
        fieldErrors: Map.of(state.fieldErrors)..remove(descriptionField),
      ),
    );
  }

  /// Adiciona os exercícios no fim da rotina, cada um com as séries padrão.
  void addExercises(List<Exercise> exercises) {
    if (exercises.isEmpty) {
      return;
    }

    _updateExercises([
      ...state.draft.exercises,
      for (final exercise in exercises)
        WorkoutExerciseDraft(
          localId: _nextLocalId++,
          exerciseId: exercise.id,
          exercise: exercise,
          sets: List.unmodifiable(
            List.filled(WorkoutDraft.initialSetCount, const WorkoutSetDraft()),
          ),
        ),
    ], clearExercisesError: true);
  }

  void removeExercise(int localId) {
    _updateExercises([
      for (final exercise in state.draft.exercises)
        if (exercise.localId != localId) exercise,
    ]);
  }

  /// Move o exercício de [oldIndex] para [newIndex] (posição final na lista).
  void moveExercise(int oldIndex, int newIndex) {
    final exercises = [...state.draft.exercises];
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= exercises.length ||
        newIndex < 0 ||
        newIndex >= exercises.length) {
      return;
    }

    exercises.insert(newIndex, exercises.removeAt(oldIndex));
    _updateExercises(exercises);
  }

  /// Nova série copiando a última (o padrão mais comum é repetir a carga).
  void addSet(int localId) {
    _updateSets(localId, (sets) => [...sets, sets.lastOrNull ?? const WorkoutSetDraft()]);
  }

  /// Remove a série; o exercício sempre fica com ao menos uma.
  void removeSet(int localId, int setIndex) {
    _updateSets(localId, (sets) {
      if (sets.length <= 1 || setIndex < 0 || setIndex >= sets.length) {
        return sets;
      }
      return [...sets]..removeAt(setIndex);
    });
  }

  /// Atualiza uma série ou, com [applyToAll], todas as séries do exercício.
  void updateSet(int localId, int setIndex, WorkoutSetDraft set, {bool applyToAll = false}) {
    _updateSets(localId, (sets) {
      if (setIndex < 0 || setIndex >= sets.length) {
        return sets;
      }
      return [
        for (final (index, current) in sets.indexed)
          applyToAll || index == setIndex ? set : current,
      ];
    });
  }

  Future<void> save() async {
    if (state.isSaving || state.status != WorkoutEditorStatus.ready) {
      return;
    }

    final draft = state.draft;
    final fieldErrors = {
      nameField: ?_nameError(draft.name),
      descriptionField: ?Validators.workoutDescription(draft.description),
    };
    final exercisesError = draft.exercises.isEmpty
        ? 'Adicione ao menos um exercício à rotina.'
        : null;

    if (fieldErrors.isNotEmpty || exercisesError != null) {
      emit(
        state.copyWith(
          fieldErrors: fieldErrors,
          exercisesError: () => exercisesError,
          saveError: () => null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSaving: true,
        fieldErrors: const {},
        exercisesError: () => null,
        saveError: () => null,
      ),
    );

    try {
      await _saveWorkout(draft, workoutId: state.workoutId);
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
      return 'Dê um nome para a rotina.';
    }
    if (value.length > Validators.nameMaximumLength) {
      return 'O nome deve conter no máximo ${Validators.nameMaximumLength} caracteres.';
    }
    return null;
  }

  /// Erros de `name` e `description` vão para os campos; os demais (como
  /// `Exercises[0].Sets[0].Reps`) aparecem como mensagem geral.
  void _emitValidationErrors(ValidationException exception) {
    final fieldErrors = <String, String>{};
    String? exercisesError;
    final otherErrors = <String>[];

    for (final MapEntry(:key, :value) in exception.errors.entries) {
      final message = value.join('\n');
      switch (key.toLowerCase()) {
        case nameField || descriptionField:
          fieldErrors[key.toLowerCase()] = message;
        case 'exercises':
          exercisesError = message;
        default:
          otherErrors.addAll(value);
      }
    }

    final hasAnyError = fieldErrors.isNotEmpty || exercisesError != null || otherErrors.isNotEmpty;

    emit(
      state.copyWith(
        isSaving: false,
        fieldErrors: fieldErrors,
        exercisesError: () => exercisesError,
        saveError: () => hasAnyError
            ? (otherErrors.isEmpty ? null : otherErrors.toSet().join('\n'))
            : exception.message,
      ),
    );
  }

  void _updateExercises(List<WorkoutExerciseDraft> exercises, {bool clearExercisesError = false}) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(exercises: exercises),
        exercisesError: clearExercisesError ? () => null : null,
      ),
    );
  }

  void _updateSets(int localId, List<WorkoutSetDraft> Function(List<WorkoutSetDraft> sets) update) {
    _updateExercises([
      for (final exercise in state.draft.exercises)
        exercise.localId == localId ? exercise.withSets(update(exercise.sets)) : exercise,
    ]);
  }
}
