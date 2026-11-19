import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/exercises/domain/entities/exercise.dart';
import 'package:tafortin/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:tafortin/features/workouts/domain/entities/workout.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_draft.dart';
import 'package:tafortin/features/workouts/domain/repositories/workout_repository.dart';
import 'package:tafortin/features/workouts/domain/usecases/get_workout_editor_data_usecase.dart';

class _MockWorkoutRepository extends Mock implements WorkoutRepository {}

class _MockExerciseRepository extends Mock implements ExerciseRepository {}

const _supino = Exercise(id: 1, name: 'Supino reto', muscleGroup: MuscleGroup.chest);
const _crucifixo = Exercise(id: 2, name: 'crucifixo', muscleGroup: MuscleGroup.chest);
const _agachamento = Exercise(id: 3, name: 'Agachamento', muscleGroup: MuscleGroup.legs);

void main() {
  late _MockWorkoutRepository workouts;
  late _MockExerciseRepository exercises;
  late GetWorkoutEditorDataUseCase useCase;

  setUp(() {
    workouts = _MockWorkoutRepository();
    exercises = _MockExerciseRepository();
    useCase = GetWorkoutEditorDataUseCase(workouts, exercises);

    when(() => exercises.getExercisesById()).thenAnswer(
      (_) async => {
        for (final exercise in [_supino, _crucifixo, _agachamento]) exercise.id: exercise,
      },
    );
  });

  test('na criação, devolve o catálogo em ordem alfabética e um rascunho vazio', () async {
    final data = await useCase();

    expect(data.catalog, [_agachamento, _crucifixo, _supino]);
    expect(data.draft, const WorkoutDraft());
    verifyNever(() => workouts.getWorkout(any()));
  });

  test('na edição, converte a rotina mantendo a ordem e as séries planejadas', () async {
    when(() => workouts.getWorkout(5)).thenAnswer(
      (_) async => const Workout(
        id: 5,
        name: 'Treino A',
        description: 'Peito',
        exercises: [
          WorkoutExercise(
            id: 50,
            exerciseId: 1,
            sequence: 1,
            sets: [
              WorkoutSet(
                id: 500,
                setNumber: 1,
                reps: 8,
                targetWeight: 40,
                restDuration: Duration(seconds: 120),
              ),
            ],
          ),
          // Exercício que saiu do catálogo e rotina antiga sem séries.
          WorkoutExercise(id: 51, exerciseId: 99, sequence: 2),
        ],
      ),
    );

    final data = await useCase(workoutId: 5);

    expect(data.draft.name, 'Treino A');
    expect(data.draft.description, 'Peito');
    expect(data.draft.exercises, [
      const WorkoutExerciseDraft(
        localId: 0,
        exerciseId: 1,
        exercise: _supino,
        sets: [WorkoutSetDraft(reps: 8, targetWeight: 40, restDuration: Duration(seconds: 120))],
      ),
      const WorkoutExerciseDraft(localId: 1, exerciseId: 99, sets: [WorkoutSetDraft()]),
    ]);
    expect(data.draft.exercises.last.name, 'Exercício 99');
  });

  test('propaga a falha do catálogo', () async {
    when(() => exercises.getExercisesById()).thenThrow(const NetworkException());

    expect(useCase(), throwsA(isA<NetworkException>()));
  });
}
