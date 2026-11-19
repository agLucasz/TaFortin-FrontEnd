import '../../domain/entities/workout.dart';

/// `WorkoutDto` de `GET /api/workouts` e `GET /api/workouts/{id}`.
class WorkoutModel {
  const WorkoutModel({
    required this.workoutId,
    required this.name,
    this.description,
    required this.exercises,
  });

  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    return WorkoutModel(
      workoutId: json['workoutId'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      exercises: [
        for (final item in json['exercises'] as List? ?? const [])
          WorkoutExerciseModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final int workoutId;
  final String name;
  final String? description;
  final List<WorkoutExerciseModel> exercises;

  Workout toEntity() => Workout(
    id: workoutId,
    name: name,
    description: description,
    exercises: [for (final exercise in exercises) exercise.toEntity()]
      ..sort((a, b) => a.sequence.compareTo(b.sequence)),
  );
}

/// `WorkoutExerciseDto`.
class WorkoutExerciseModel {
  const WorkoutExerciseModel({
    required this.workoutExerciseId,
    required this.exerciseId,
    required this.sequence,
    required this.sets,
  });

  factory WorkoutExerciseModel.fromJson(Map<String, dynamic> json) {
    return WorkoutExerciseModel(
      workoutExerciseId: json['workoutExerciseId'] as int,
      exerciseId: json['exerciseId'] as int,
      sequence: json['sequence'] as int,
      sets: [
        for (final item in json['sets'] as List? ?? const [])
          WorkoutSetModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final int workoutExerciseId;
  final int exerciseId;
  final int sequence;
  final List<WorkoutSetModel> sets;

  WorkoutExercise toEntity() => WorkoutExercise(
    id: workoutExerciseId,
    exerciseId: exerciseId,
    sequence: sequence,
    sets: [for (final set in sets) set.toEntity()]
      ..sort((a, b) => a.setNumber.compareTo(b.setNumber)),
  );
}

/// `WorkoutSetDto`. `restDuration` vem em segundos.
class WorkoutSetModel {
  const WorkoutSetModel({
    required this.workoutSetId,
    required this.setNumber,
    required this.reps,
    required this.targetWeight,
    required this.restDurationSeconds,
  });

  factory WorkoutSetModel.fromJson(Map<String, dynamic> json) {
    return WorkoutSetModel(
      workoutSetId: json['workoutSetId'] as int,
      setNumber: json['setNumber'] as int,
      reps: json['reps'] as int,
      targetWeight: (json['targetWeight'] as num).toDouble(),
      restDurationSeconds: json['restDuration'] as int,
    );
  }

  final int workoutSetId;
  final int setNumber;
  final int reps;
  final double targetWeight;
  final int restDurationSeconds;

  WorkoutSet toEntity() => WorkoutSet(
    id: workoutSetId,
    setNumber: setNumber,
    reps: reps,
    targetWeight: targetWeight,
    restDuration: Duration(seconds: restDurationSeconds),
  );
}
