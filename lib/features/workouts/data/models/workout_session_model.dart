import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/workout_session.dart';

/// `WorkoutSessionDto` de `/api/workoutsessions`.
class WorkoutSessionModel {
  const WorkoutSessionModel({
    required this.workoutSessionId,
    required this.workoutId,
    required this.startedAt,
    this.finishedAt,
    required this.status,
    required this.exercises,
  });

  factory WorkoutSessionModel.fromJson(Map<String, dynamic> json) {
    final finishedAt = json['finishedAt'] as String?;

    return WorkoutSessionModel(
      workoutSessionId: json['workoutSessionId'] as int,
      workoutId: json['workoutId'] as int,
      startedAt: AppDateUtils.parseApiDateTime(json['startedAt'] as String),
      finishedAt: finishedAt == null ? null : AppDateUtils.parseApiDateTime(finishedAt),
      status: WorkoutSessionStatus.fromValue(json['status'] as int),
      exercises: [
        for (final item in json['exercises'] as List? ?? const [])
          WorkoutSessionExerciseModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final int workoutSessionId;
  final int workoutId;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final WorkoutSessionStatus status;
  final List<WorkoutSessionExerciseModel> exercises;

  WorkoutSession toEntity() => WorkoutSession(
    id: workoutSessionId,
    workoutId: workoutId,
    startedAt: startedAt,
    finishedAt: finishedAt,
    status: status,
    exercises: [for (final exercise in exercises) exercise.toEntity()]
      ..sort((a, b) => a.sequence.compareTo(b.sequence)),
  );
}

/// `WorkoutSessionExerciseDto`.
class WorkoutSessionExerciseModel {
  const WorkoutSessionExerciseModel({
    required this.workoutSessionExerciseId,
    required this.exerciseId,
    required this.sequence,
    required this.sets,
  });

  factory WorkoutSessionExerciseModel.fromJson(Map<String, dynamic> json) {
    return WorkoutSessionExerciseModel(
      workoutSessionExerciseId: json['workoutSessionExerciseId'] as int,
      exerciseId: json['exerciseId'] as int,
      sequence: json['sequence'] as int,
      sets: [
        for (final item in json['sets'] as List? ?? const [])
          WorkoutSessionSetModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final int workoutSessionExerciseId;
  final int exerciseId;
  final int sequence;
  final List<WorkoutSessionSetModel> sets;

  WorkoutSessionExercise toEntity() => WorkoutSessionExercise(
    id: workoutSessionExerciseId,
    exerciseId: exerciseId,
    sequence: sequence,
    sets: [for (final set in sets) set.toEntity()]
      ..sort((a, b) => a.setNumber.compareTo(b.setNumber)),
  );
}

/// `WorkoutSessionSetDto`, também devolvido por `POST /{id}/sets`.
class WorkoutSessionSetModel {
  const WorkoutSessionSetModel({
    required this.workoutSessionSetId,
    required this.setNumber,
    required this.actualReps,
    required this.actualWeight,
  });

  factory WorkoutSessionSetModel.fromJson(Map<String, dynamic> json) {
    return WorkoutSessionSetModel(
      workoutSessionSetId: json['workoutSessionSetId'] as int,
      setNumber: json['setNumber'] as int,
      actualReps: json['actualReps'] as int,
      actualWeight: (json['actualWeight'] as num).toDouble(),
    );
  }

  final int workoutSessionSetId;
  final int setNumber;
  final int actualReps;
  final double actualWeight;

  WorkoutSessionSet toEntity() => WorkoutSessionSet(
    id: workoutSessionSetId,
    setNumber: setNumber,
    reps: actualReps,
    weight: actualWeight,
  );
}

/// Corpo de `POST /api/workoutsessions/{id}/sets` (`AddWorkoutSetCommand`).
class AddWorkoutSetRequest {
  const AddWorkoutSetRequest({
    required this.workoutSessionExerciseId,
    required this.setNumber,
    required this.actualReps,
    required this.actualWeight,
  });

  final int workoutSessionExerciseId;
  final int setNumber;
  final int actualReps;
  final double actualWeight;

  Map<String, dynamic> toJson() => {
    'workoutSessionExerciseId': workoutSessionExerciseId,
    'setNumber': setNumber,
    'actualReps': actualReps,
    'actualWeight': actualWeight,
  };
}
