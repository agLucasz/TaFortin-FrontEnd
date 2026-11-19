import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/workouts/data/models/save_workout_request.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_draft.dart';

void main() {
  test('monta o CreateWorkoutCommand com sequência, número da série e descanso em segundos', () {
    const draft = WorkoutDraft(
      name: '  Treino A ',
      description: 'Peito e tríceps',
      exercises: [
        WorkoutExerciseDraft(
          localId: 7,
          exerciseId: 31,
          sets: [
            WorkoutSetDraft(reps: 12, targetWeight: 20, restDuration: Duration(seconds: 90)),
            WorkoutSetDraft(reps: 10, targetWeight: 22.5, restDuration: Duration(minutes: 2)),
          ],
        ),
        WorkoutExerciseDraft(localId: 3, exerciseId: 8, sets: [WorkoutSetDraft()]),
      ],
    );

    expect(const SaveWorkoutRequest(draft).toJson(), {
      'name': 'Treino A',
      'description': 'Peito e tríceps',
      'exercises': [
        {
          'exerciseId': 31,
          'sequence': 1,
          'sets': [
            {'setNumber': 1, 'reps': 12, 'targetWeight': 20.0, 'restDuration': 90},
            {'setNumber': 2, 'reps': 10, 'targetWeight': 22.5, 'restDuration': 120},
          ],
        },
        {
          'exerciseId': 8,
          'sequence': 2,
          'sets': [
            {'setNumber': 1, 'reps': 10, 'targetWeight': 0.0, 'restDuration': 60},
          ],
        },
      ],
    });
  });

  test('envia descrição em branco como null', () {
    const draft = WorkoutDraft(name: 'Treino B', description: '   ');

    expect(const SaveWorkoutRequest(draft).toJson()['description'], isNull);
  });
}
