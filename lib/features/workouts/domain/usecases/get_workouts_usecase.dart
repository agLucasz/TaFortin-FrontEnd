import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

class GetWorkoutsUseCase {
  const GetWorkoutsUseCase(this._repository);

  final WorkoutRepository _repository;

  /// Rotinas na ordem em que se revezam (ordem de criação).
  Future<List<Workout>> call() => _repository.getWorkouts();
}
