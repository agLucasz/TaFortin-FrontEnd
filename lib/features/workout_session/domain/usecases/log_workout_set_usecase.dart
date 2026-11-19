import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';

/// Registra uma série executada. A API não aceita peso negativo.
class LogWorkoutSetUseCase {
  const LogWorkoutSetUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<WorkoutSessionSet> call({
    required int sessionId,
    required int sessionExerciseId,
    required int setNumber,
    required int reps,
    required double weight,
  }) {
    return _repository.addSet(
      sessionId: sessionId,
      sessionExerciseId: sessionExerciseId,
      setNumber: setNumber,
      reps: reps,
      weight: weight < 0 ? 0 : weight,
    );
  }
}
