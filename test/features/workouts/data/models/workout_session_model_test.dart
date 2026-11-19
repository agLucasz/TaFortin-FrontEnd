import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/workouts/data/models/workout_model.dart';
import 'package:tafortin/features/workouts/data/models/workout_session_model.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_session.dart';

Map<String, dynamic> _plannedSet(int number, {int reps = 10, num weight = 40, int rest = 90}) => {
  'workoutSetId': number,
  'setNumber': number,
  'reps': reps,
  'targetWeight': weight,
  'restDuration': rest,
};

void main() {
  test('WorkoutSessionModel lê o JSON da API', () {
    final session = WorkoutSessionModel.fromJson({
      'workoutSessionId': 10,
      'workoutId': 2,
      // Vem do banco sem o sufixo de fuso, mas é UTC.
      'startedAt': '2026-10-30T12:00:00',
      'finishedAt': null,
      'status': 1,
      'exercises': [
        {'workoutSessionExerciseId': 2, 'exerciseId': 6, 'sequence': 2, 'sets': []},
        {
          'workoutSessionExerciseId': 1,
          'exerciseId': 5,
          'sequence': 1,
          'sets': [
            {'workoutSessionSetId': 1, 'setNumber': 1, 'actualReps': 10, 'actualWeight': 42.5},
          ],
        },
      ],
    }).toEntity();

    expect(session.status, WorkoutSessionStatus.inProgress);
    expect(session.startedAt.toUtc(), DateTime.utc(2026, 10, 30, 12));
    expect(session.finishedAt, isNull);
    expect(session.exerciseCount, 2);
    expect(session.loggedSetCount, 1);
    // Ordenados pela sequência da rotina.
    expect(session.exercises.first.id, 1);
    expect(
      session.exercises.first.sets.single,
      const WorkoutSessionSet(id: 1, setNumber: 1, reps: 10, weight: 42.5),
    );
  });

  test('WorkoutModel lê séries, peso e descanso', () {
    final workout = WorkoutModel.fromJson({
      'workoutId': 1,
      'name': 'Treino A',
      'description': ' Peito e tríceps ',
      'exercises': [
        {
          'workoutExerciseId': 1,
          'exerciseId': 5,
          'sequence': 1,
          'sets': [_plannedSet(1), _plannedSet(2), _plannedSet(3)],
        },
        {
          'workoutExerciseId': 2,
          'exerciseId': 6,
          'sequence': 2,
          'sets': [_plannedSet(1, weight: 20, rest: 60), _plannedSet(2)],
        },
      ],
    }).toEntity();

    expect(workout.exerciseCount, 2);
    expect(workout.setCount, 5);
    expect(workout.displayName, 'Treino A · Peito e tríceps');
    expect(workout.exercises[1].sets.first.targetWeight, 20.0);
    expect(workout.exercises[1].sets.first.restDuration, const Duration(seconds: 60));
    // 5 séries × 40s de execução + descansos (4 × 90s + 60s).
    expect(workout.estimatedDuration, const Duration(seconds: 5 * 40 + 4 * 90 + 60));
  });

  test('completedExerciseCount considera as séries planejadas na rotina', () {
    final workout = WorkoutModel.fromJson({
      'workoutId': 1,
      'name': 'Treino A',
      'exercises': [
        {
          'workoutExerciseId': 1,
          'exerciseId': 5,
          'sequence': 1,
          'sets': [_plannedSet(1), _plannedSet(2)],
        },
        {
          'workoutExerciseId': 2,
          'exerciseId': 6,
          'sequence': 2,
          'sets': [_plannedSet(1), _plannedSet(2)],
        },
      ],
    }).toEntity();

    const set = WorkoutSessionSet(id: 1, setNumber: 1, reps: 10, weight: 40);
    final session = WorkoutSession(
      id: 1,
      workoutId: 1,
      startedAt: DateTime(2026),
      status: WorkoutSessionStatus.inProgress,
      exercises: const [
        WorkoutSessionExercise(id: 1, exerciseId: 5, sequence: 1, sets: [set, set]),
        WorkoutSessionExercise(id: 2, exerciseId: 6, sequence: 2, sets: [set]),
      ],
    );

    expect(session.completedExerciseCount(workout), 1);
  });
}
