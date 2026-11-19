import 'package:equatable/equatable.dart';

/// Série planejada de um exercício da rotina.
class WorkoutSet extends Equatable {
  const WorkoutSet({
    required this.id,
    required this.setNumber,
    required this.reps,
    required this.targetWeight,
    required this.restDuration,
  });

  final int id;
  final int setNumber;
  final int reps;
  final double targetWeight;

  /// Descanso depois da série.
  final Duration restDuration;

  @override
  List<Object?> get props => [id, setNumber, reps, targetWeight, restDuration];
}

/// Exercício dentro de uma rotina, com as séries planejadas.
class WorkoutExercise extends Equatable {
  const WorkoutExercise({
    required this.id,
    required this.exerciseId,
    required this.sequence,
    this.sets = const [],
  });

  final int id;

  /// Exercício do catálogo (`/api/exercises`).
  final int exerciseId;
  final int sequence;
  final List<WorkoutSet> sets;

  @override
  List<Object?> get props => [id, exerciseId, sequence, sets];
}

/// Rotina de treino criada pelo usuário (ex.: "Treino A").
class Workout extends Equatable {
  const Workout({
    required this.id,
    required this.name,
    this.description,
    this.exercises = const [],
  });

  /// Estimativa do tempo de execução de uma série, sem o descanso.
  static const setExecutionTime = Duration(seconds: 40);

  final int id;
  final String name;
  final String? description;
  final List<WorkoutExercise> exercises;

  int get exerciseCount => exercises.length;

  int get setCount => exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  /// Duração estimada: execução de cada série mais o descanso planejado.
  Duration get estimatedDuration => exercises
      .expand((exercise) => exercise.sets)
      .fold(Duration.zero, (total, set) => total + setExecutionTime + set.restDuration);

  /// Descrição sem espaços extras, ou `null` quando vazia.
  String? get details {
    final value = description?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  /// `Treino A · Peito e tríceps`, ou só o nome quando não há descrição.
  String get displayName => details == null ? name : '$name · $details';

  /// Plano do exercício de uma sessão. A sessão copia `ExerciseId` e
  /// `Sequence` da rotina ao começar; se a rotina mudou depois disso, cai para
  /// o primeiro exercício com o mesmo `ExerciseId`.
  WorkoutExercise? planFor({required int exerciseId, required int sequence}) {
    return exercises
            .where((item) => item.exerciseId == exerciseId && item.sequence == sequence)
            .firstOrNull ??
        exercises.where((item) => item.exerciseId == exerciseId).firstOrNull;
  }

  @override
  List<Object?> get props => [id, name, description, exercises];
}
