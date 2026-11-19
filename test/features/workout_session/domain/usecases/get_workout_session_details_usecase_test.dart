import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/exercises/domain/entities/exercise.dart';
import 'package:tafortin/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:tafortin/features/workout_session/domain/usecases/get_workout_session_details_usecase.dart';
import 'package:tafortin/features/workouts/domain/entities/workout.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_session.dart';
import 'package:tafortin/features/workouts/domain/repositories/workout_repository.dart';

class _MockWorkoutRepository extends Mock implements WorkoutRepository {}

class _MockExerciseRepository extends Mock implements ExerciseRepository {}

const _supino = Exercise(id: 5, name: 'Supino reto', muscleGroup: MuscleGroup.chest);
const _crucifixo = Exercise(id: 6, name: 'Crucifixo máquina', muscleGroup: MuscleGroup.chest);

WorkoutSet _planned(int number, {double weight = 40}) => WorkoutSet(
  id: number,
  setNumber: number,
  reps: 10,
  targetWeight: weight,
  restDuration: const Duration(seconds: 90),
);

WorkoutSessionSet _done(int number, double weight) =>
    WorkoutSessionSet(id: number, setNumber: number, reps: 10, weight: weight);

final _workout = Workout(
  id: 1,
  name: 'Treino A',
  description: 'Peito e tríceps',
  exercises: [
    WorkoutExercise(id: 1, exerciseId: 5, sequence: 1, sets: [_planned(1), _planned(2)]),
    WorkoutExercise(id: 2, exerciseId: 6, sequence: 2, sets: [_planned(1, weight: 35)]),
  ],
);

WorkoutSession _session(
  int id,
  DateTime startedAt, {
  List<WorkoutSessionExercise> exercises = const [],
  WorkoutSessionStatus status = WorkoutSessionStatus.completed,
}) {
  return WorkoutSession(
    id: id,
    workoutId: 1,
    startedAt: startedAt,
    status: status,
    exercises: exercises,
  );
}

final _current = _session(
  10,
  DateTime(2026, 10, 30, 18),
  status: WorkoutSessionStatus.inProgress,
  exercises: [
    WorkoutSessionExercise(id: 100, exerciseId: 5, sequence: 1, sets: [_done(1, 42.5)]),
    const WorkoutSessionExercise(id: 101, exerciseId: 6, sequence: 2),
  ],
);

void main() {
  late _MockWorkoutRepository workouts;
  late _MockExerciseRepository exercises;
  late GetWorkoutSessionDetailsUseCase useCase;

  setUp(() {
    workouts = _MockWorkoutRepository();
    exercises = _MockExerciseRepository();
    useCase = GetWorkoutSessionDetailsUseCase(workouts, exercises);

    when(() => workouts.getWorkout(1)).thenAnswer((_) async => _workout);
    when(() => exercises.getExercisesById()).thenAnswer((_) async => {5: _supino, 6: _crucifixo});
  });

  test('junta plano da rotina, catálogo, séries feitas e treino anterior', () async {
    when(() => workouts.getSessions()).thenAnswer(
      (_) async => [
        // Mais antigo: não deve ser usado como "anterior".
        _session(
          1,
          DateTime(2026, 10, 20),
          exercises: [
            WorkoutSessionExercise(id: 1, exerciseId: 5, sequence: 1, sets: [_done(1, 30)]),
          ],
        ),
        _session(
          2,
          DateTime(2026, 10, 27),
          exercises: [
            WorkoutSessionExercise(
              id: 2,
              exerciseId: 5,
              sequence: 1,
              sets: [_done(1, 40), _done(2, 40)],
            ),
          ],
        ),
        _current,
        // Posterior à sessão atual: também ignorado.
        _session(
          3,
          DateTime(2026, 10, 31),
          exercises: [
            WorkoutSessionExercise(id: 3, exerciseId: 6, sequence: 2, sets: [_done(1, 99)]),
          ],
        ),
      ],
    );

    final details = await useCase(10);

    expect(details.workoutName, 'Treino A');
    expect(details.workoutDescription, 'Peito e tríceps');
    expect(details.totalCount, 2);

    final supino = details.exercises[0];
    expect(supino.name, 'Supino reto');
    expect(supino.totalSets, 2);
    expect(supino.completedSets, 1);
    expect(supino.suggestedWeight, 42.5);
    expect(supino.previousFor(2), _done(2, 40));

    final crucifixo = details.exercises[1];
    expect(crucifixo.suggestedWeight, 35);
    expect(crucifixo.previousSets, isEmpty);
    expect(details.firstPending, supino);
  });

  test('sem o catálogo, usa um nome genérico e continua funcionando', () async {
    when(() => workouts.getSessions()).thenAnswer((_) async => [_current]);
    when(() => exercises.getExercisesById()).thenThrow(const NetworkException());

    final details = await useCase(10);

    expect(details.exercises.first.name, 'Exercício 5');
    expect(details.exercises.first.totalSets, 2);
  });

  test('se a rotina foi excluída, usa o plano padrão', () async {
    when(() => workouts.getSessions()).thenAnswer((_) async => [_current]);
    when(() => workouts.getWorkout(1)).thenThrow(const NotFoundException('Não encontrado'));

    final details = await useCase(10);

    expect(details.workoutName, 'Treino');
    expect(details.exercises.first.totalSets, WorkoutSession.defaultSetCount);
    expect(details.exercises.first.targetReps(2), 10);
  });

  test('falha quando a sessão não existe', () async {
    when(() => workouts.getSessions()).thenAnswer((_) async => []);

    expect(useCase(10), throwsA(isA<NotFoundException>()));
  });
}
