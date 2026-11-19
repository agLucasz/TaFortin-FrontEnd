import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';

class FinishWorkoutSessionUseCase {
  const FinishWorkoutSessionUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<WorkoutSession> call(int sessionId) => _repository.finishSession(sessionId);
}
