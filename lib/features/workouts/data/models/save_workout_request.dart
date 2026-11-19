import '../../domain/entities/workout_draft.dart';

/// Corpo de `POST /api/workouts` e `PUT /api/workouts/{id}`
/// (`CreateWorkoutCommand` / `UpdateWorkoutCommand`).
class SaveWorkoutRequest {
  const SaveWorkoutRequest(this.draft);

  final WorkoutDraft draft;

  Map<String, dynamic> toJson() {
    final description = draft.description.trim();

    return {
      'name': draft.name.trim(),
      'description': description.isEmpty ? null : description,
      'exercises': [
        for (final (index, exercise) in draft.exercises.indexed)
          {
            'exerciseId': exercise.exerciseId,
            'sequence': index + 1,
            'sets': [
              for (final (setIndex, set) in exercise.sets.indexed)
                {
                  'setNumber': setIndex + 1,
                  'reps': set.reps,
                  'targetWeight': set.targetWeight,
                  // A API recebe o descanso em segundos.
                  'restDuration': set.restDuration.inSeconds,
                },
            ],
          },
      ],
    };
  }
}
