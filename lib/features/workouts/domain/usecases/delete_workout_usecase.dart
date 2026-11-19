import '../repositories/workout_repository.dart';

class DeleteWorkoutUseCase {
  const DeleteWorkoutUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<void> call(int workoutId) => _repository.deleteWorkout(workoutId);
}
