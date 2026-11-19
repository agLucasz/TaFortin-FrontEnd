import '../repositories/workout_repository.dart';

/// Emite sempre que uma rotina é criada, alterada ou excluída.
class WatchWorkoutChangesUseCase {
  const WatchWorkoutChangesUseCase(this._repository);

  final WorkoutRepository _repository;

  Stream<void> call() => _repository.changes;
}
