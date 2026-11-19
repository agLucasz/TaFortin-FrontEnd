import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../exercises/domain/entities/exercise.dart';
import '../../../workouts/domain/entities/workout.dart';
import '../../../workouts/domain/entities/workout_session.dart';

/// Exercício de uma sessão em andamento, reunindo o que foi planejado na
/// rotina, o que já foi feito e o que foi feito no treino anterior.
class SessionExercise extends Equatable {
  const SessionExercise({
    required this.id,
    required this.exerciseId,
    required this.sequence,
    this.exercise,
    this.plannedSets = const [],
    this.loggedSets = const [],
    this.previousSets = const [],
  });

  static const defaultReps = 10;
  static const defaultRest = Duration(seconds: 60);

  /// `WorkoutSessionExerciseId`.
  final int id;
  final int exerciseId;
  final int sequence;

  /// Dados do catálogo; `null` se o catálogo não estiver disponível.
  final Exercise? exercise;
  final List<WorkoutSet> plannedSets;
  final List<WorkoutSessionSet> loggedSets;

  /// Séries deste exercício na última sessão em que ele foi feito.
  final List<WorkoutSessionSet> previousSets;

  String get name => exercise?.name ?? 'Exercício $exerciseId';

  int get totalSets {
    final planned = plannedSets.isEmpty ? WorkoutSession.defaultSetCount : plannedSets.length;
    return math.max(planned, loggedSets.length);
  }

  int get completedSets => loggedSets.length;

  bool get isDone => completedSets >= totalSets;

  bool get isStarted => loggedSets.isNotEmpty;

  int get nextSetNumber => loggedSets.length + 1;

  /// Série planejada para [setNumber]; séries extras repetem a última.
  WorkoutSet? plannedSet(int setNumber) {
    if (plannedSets.isEmpty) {
      return null;
    }
    return plannedSets[math.min(setNumber, plannedSets.length) - 1];
  }

  int targetReps(int setNumber) {
    return plannedSet(setNumber)?.reps ?? loggedSets.lastOrNull?.reps ?? defaultReps;
  }

  Duration restAfter(int setNumber) => plannedSet(setNumber)?.restDuration ?? defaultRest;

  /// Peso sugerido para a próxima série: o da última série feita hoje (o
  /// usuário pode ter ajustado), senão o do plano, senão o do treino anterior.
  double get suggestedWeight {
    return loggedSets.lastOrNull?.weight ??
        plannedSet(nextSetNumber)?.targetWeight ??
        previousSets.lastOrNull?.weight ??
        0;
  }

  /// Mesma série no treino anterior (ou a última, se ele teve menos séries).
  WorkoutSessionSet? previousFor(int setNumber) {
    return previousSets.where((set) => set.setNumber == setNumber).firstOrNull ??
        previousSets.lastOrNull;
  }

  SessionExercise withLoggedSet(WorkoutSessionSet set) {
    return SessionExercise(
      id: id,
      exerciseId: exerciseId,
      sequence: sequence,
      exercise: exercise,
      plannedSets: plannedSets,
      loggedSets: [...loggedSets, set]..sort((a, b) => a.setNumber.compareTo(b.setNumber)),
      previousSets: previousSets,
    );
  }

  @override
  List<Object?> get props => [
    id,
    exerciseId,
    sequence,
    exercise,
    plannedSets,
    loggedSets,
    previousSets,
  ];
}
