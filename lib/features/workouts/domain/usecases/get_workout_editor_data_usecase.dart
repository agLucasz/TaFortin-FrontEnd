import '../../../exercises/domain/entities/exercise.dart';
import '../../../exercises/domain/repositories/exercise_repository.dart';
import '../entities/workout.dart';
import '../entities/workout_draft.dart';
import '../entities/workout_editor_data.dart';
import '../repositories/workout_repository.dart';

/// Carrega o catálogo de exercícios e, na edição, a rotina convertida em
/// rascunho. Sem o catálogo não dá para escolher exercícios, então a falha
/// dele impede a abertura do editor.
class GetWorkoutEditorDataUseCase {
  const GetWorkoutEditorDataUseCase(this._workoutRepository, this._exerciseRepository);

  final WorkoutRepository _workoutRepository;
  final ExerciseRepository _exerciseRepository;

  Future<WorkoutEditorData> call({int? workoutId}) async {
    late final Map<int, Exercise> catalog;
    Workout? workout;

    await Future.wait([
      _exerciseRepository.getExercisesById().then((value) => catalog = value),
      if (workoutId != null)
        _workoutRepository.getWorkout(workoutId).then((value) => workout = value),
    ]);

    final sortedCatalog = catalog.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return WorkoutEditorData(
      catalog: sortedCatalog,
      draft: workout == null ? const WorkoutDraft() : _toDraft(workout!, catalog),
    );
  }

  static WorkoutDraft _toDraft(Workout workout, Map<int, Exercise> catalog) {
    return WorkoutDraft(
      name: workout.name,
      description: workout.description ?? '',
      exercises: [
        for (final (index, exercise) in workout.exercises.indexed)
          WorkoutExerciseDraft(
            localId: index,
            exerciseId: exercise.exerciseId,
            exercise: catalog[exercise.exerciseId],
            sets: exercise.sets.isEmpty
                ? const [WorkoutSetDraft()]
                : [for (final set in exercise.sets) WorkoutSetDraft.fromSet(set)],
          ),
      ],
    );
  }
}
