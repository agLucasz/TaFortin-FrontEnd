import 'package:equatable/equatable.dart';

import '../../../exercises/domain/entities/exercise.dart';
import 'workout.dart';
import 'workout_session.dart';

/// Série sendo montada no editor de rotina.
class WorkoutSetDraft extends Equatable {
  const WorkoutSetDraft({
    this.reps = defaultReps,
    this.targetWeight = 0,
    this.restDuration = defaultRest,
  });

  factory WorkoutSetDraft.fromSet(WorkoutSet set) {
    return WorkoutSetDraft(
      reps: set.reps,
      targetWeight: set.targetWeight,
      restDuration: set.restDuration,
    );
  }

  // Mesmos padrões usados no treino quando a rotina não define a série.
  static const defaultReps = 10;
  static const defaultRest = Duration(seconds: 60);

  static const maxReps = 100;
  static const maxWeight = 999.0;
  static const weightStep = 2.5;
  static const restStep = Duration(seconds: 15);
  static const maxRest = Duration(minutes: 10);

  final int reps;
  final double targetWeight;
  final Duration restDuration;

  WorkoutSetDraft copyWith({int? reps, double? targetWeight, Duration? restDuration}) {
    return WorkoutSetDraft(
      reps: (reps ?? this.reps).clamp(1, maxReps),
      targetWeight: (targetWeight ?? this.targetWeight).clamp(0, maxWeight).toDouble(),
      restDuration: _clampRest(restDuration ?? this.restDuration),
    );
  }

  static Duration _clampRest(Duration value) {
    if (value.isNegative) {
      return Duration.zero;
    }
    return value > maxRest ? maxRest : value;
  }

  @override
  List<Object?> get props => [reps, targetWeight, restDuration];
}

/// Exercício da rotina sendo montada, com as séries planejadas.
class WorkoutExerciseDraft extends Equatable {
  const WorkoutExerciseDraft({
    required this.localId,
    required this.exerciseId,
    this.exercise,
    required this.sets,
  });

  /// Identifica o item na tela (ex.: ao reordenar); não vai para a API.
  final int localId;

  /// Exercício do catálogo (`/api/exercises`).
  final int exerciseId;

  /// Dados do catálogo; `null` se o exercício não estiver mais nele.
  final Exercise? exercise;

  /// Sempre com ao menos uma série (exigência da API).
  final List<WorkoutSetDraft> sets;

  String get name => exercise?.name ?? 'Exercício $exerciseId';

  WorkoutExerciseDraft withSets(List<WorkoutSetDraft> sets) {
    return WorkoutExerciseDraft(
      localId: localId,
      exerciseId: exerciseId,
      exercise: exercise,
      sets: List.unmodifiable(sets),
    );
  }

  @override
  List<Object?> get props => [localId, exerciseId, exercise, sets];
}

/// Rotina sendo criada ou editada. A ordem de [exercises] vira a `Sequence`
/// e a posição de cada série vira o `SetNumber`.
class WorkoutDraft extends Equatable {
  const WorkoutDraft({this.name = '', this.description = '', this.exercises = const []});

  /// Séries de um exercício recém-adicionado.
  static const initialSetCount = WorkoutSession.defaultSetCount;

  final String name;
  final String description;
  final List<WorkoutExerciseDraft> exercises;

  int get exerciseCount => exercises.length;

  int get setCount => exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  /// Mesma estimativa de [Workout.estimatedDuration].
  Duration get estimatedDuration => exercises
      .expand((exercise) => exercise.sets)
      .fold(Duration.zero, (total, set) => total + Workout.setExecutionTime + set.restDuration);

  WorkoutDraft copyWith({
    String? name,
    String? description,
    List<WorkoutExerciseDraft>? exercises,
  }) {
    return WorkoutDraft(
      name: name ?? this.name,
      description: description ?? this.description,
      exercises: exercises == null ? this.exercises : List.unmodifiable(exercises),
    );
  }

  @override
  List<Object?> get props => [name, description, exercises];
}
