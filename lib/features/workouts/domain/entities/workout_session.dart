import 'package:equatable/equatable.dart';

import 'workout.dart';

/// Espelha `TaFortin.Domain.Enums.WorkoutSessionStatus`.
enum WorkoutSessionStatus {
  inProgress(1),
  completed(2),
  abandoned(3);

  const WorkoutSessionStatus(this.value);

  final int value;

  static WorkoutSessionStatus fromValue(int value) {
    return values.firstWhere(
      (status) => status.value == value,
      orElse: () => throw ArgumentError.value(value, 'value', 'Status de sessão desconhecido'),
    );
  }
}

/// Série executada (o que o usuário realmente fez).
class WorkoutSessionSet extends Equatable {
  const WorkoutSessionSet({
    required this.id,
    required this.setNumber,
    required this.reps,
    required this.weight,
  });

  final int id;
  final int setNumber;
  final int reps;
  final double weight;

  @override
  List<Object?> get props => [id, setNumber, reps, weight];
}

/// Exercício de uma sessão, com as séries já registradas.
class WorkoutSessionExercise extends Equatable {
  const WorkoutSessionExercise({
    required this.id,
    required this.exerciseId,
    required this.sequence,
    this.sets = const [],
  });

  final int id;
  final int exerciseId;
  final int sequence;
  final List<WorkoutSessionSet> sets;

  @override
  List<Object?> get props => [id, exerciseId, sequence, sets];
}

/// Execução de uma rotina (histórico de treino).
class WorkoutSession extends Equatable {
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.startedAt,
    this.finishedAt,
    required this.status,
    this.exercises = const [],
  });

  /// Séries consideradas quando o exercício não tem plano na rotina.
  static const defaultSetCount = 3;

  final int id;
  final int workoutId;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final WorkoutSessionStatus status;
  final List<WorkoutSessionExercise> exercises;

  bool get isInProgress => status == WorkoutSessionStatus.inProgress;
  bool get isCompleted => status == WorkoutSessionStatus.completed;

  int get exerciseCount => exercises.length;

  int get loggedSetCount => exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  /// Quantas séries o exercício deve ter segundo o plano da rotina.
  static int plannedSetCount(WorkoutExercise? plan) {
    return plan == null || plan.sets.isEmpty ? defaultSetCount : plan.sets.length;
  }

  /// Exercícios com todas as séries planejadas registradas.
  int completedExerciseCount(Workout? workout) {
    return exercises.where((exercise) {
      final plan = workout?.planFor(exerciseId: exercise.exerciseId, sequence: exercise.sequence);
      return exercise.sets.length >= plannedSetCount(plan);
    }).length;
  }

  @override
  List<Object?> get props => [id, workoutId, startedAt, finishedAt, status, exercises];
}
