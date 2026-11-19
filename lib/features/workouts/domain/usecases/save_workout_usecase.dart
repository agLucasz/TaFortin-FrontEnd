import '../entities/workout.dart';
import '../entities/workout_draft.dart';
import '../repositories/workout_repository.dart';

/// Cria a rotina, ou atualiza a existente quando [workoutId] é informado.
class SaveWorkoutUseCase {
  const SaveWorkoutUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Workout> call(WorkoutDraft draft, {int? workoutId}) {
    final normalized = draft.copyWith(
      name: draft.name.trim(),
      description: draft.description.trim(),
    );

    return workoutId == null
        ? _repository.createWorkout(normalized)
        : _repository.updateWorkout(workoutId, normalized);
  }
}
