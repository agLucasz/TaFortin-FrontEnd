import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';

class StartWorkoutSessionUseCase {
  const StartWorkoutSessionUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<WorkoutSession> call(int workoutId) => _repository.startSession(workoutId);
}
