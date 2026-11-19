import 'package:equatable/equatable.dart';

import '../../../workouts/domain/entities/workout_session.dart';
import 'session_exercise.dart';

/// Tudo o que as telas de treino atual e de execução precisam.
class WorkoutSessionDetails extends Equatable {
  const WorkoutSessionDetails({
    required this.session,
    required this.workoutName,
    this.workoutDescription,
    required this.exercises,
  });

  final WorkoutSession session;
  final String workoutName;
  final String? workoutDescription;

  /// Na ordem da rotina.
  final List<SessionExercise> exercises;

  int get totalCount => exercises.length;

  int get completedCount => exercises.where((exercise) => exercise.isDone).length;

  bool get isAllDone => completedCount == totalCount;

  SessionExercise? exerciseById(int id) {
    return exercises.where((exercise) => exercise.id == id).firstOrNull;
  }

  /// Posição (1, 2, 3...) do exercício na rotina.
  int positionOf(int id) => exercises.indexWhere((exercise) => exercise.id == id) + 1;

  SessionExercise? get firstPending => exercises.where((exercise) => !exercise.isDone).firstOrNull;

  /// Próximo exercício pendente depois de [id], voltando ao início da lista.
  SessionExercise? nextPendingAfter(int id) {
    final start = exercises.indexWhere((exercise) => exercise.id == id);

    for (var offset = 1; offset < exercises.length; offset++) {
      final candidate = exercises[(start + offset) % exercises.length];
      if (!candidate.isDone) {
        return candidate;
      }
    }
    return null;
  }

  WorkoutSessionDetails withLoggedSet(int exerciseId, WorkoutSessionSet set) {
    return WorkoutSessionDetails(
      session: session,
      workoutName: workoutName,
      workoutDescription: workoutDescription,
      exercises: [
        for (final exercise in exercises)
          exercise.id == exerciseId ? exercise.withLoggedSet(set) : exercise,
      ],
    );
  }

  @override
  List<Object?> get props => [session, workoutName, workoutDescription, exercises];
}
