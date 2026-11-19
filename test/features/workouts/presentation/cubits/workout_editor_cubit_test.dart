import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/exercises/domain/entities/exercise.dart';
import 'package:tafortin/features/workouts/domain/entities/workout.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_draft.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_editor_data.dart';
import 'package:tafortin/features/workouts/domain/usecases/get_workout_editor_data_usecase.dart';
import 'package:tafortin/features/workouts/domain/usecases/save_workout_usecase.dart';
import 'package:tafortin/features/workouts/presentation/cubits/workout_editor_cubit.dart';
import 'package:tafortin/features/workouts/presentation/cubits/workout_editor_state.dart';

class _MockGetData extends Mock implements GetWorkoutEditorDataUseCase {}

class _MockSaveWorkout extends Mock implements SaveWorkoutUseCase {}

const _supino = Exercise(id: 1, name: 'Supino reto', muscleGroup: MuscleGroup.chest);
const _crucifixo = Exercise(id: 2, name: 'Crucifixo', muscleGroup: MuscleGroup.chest);
const _triceps = Exercise(id: 3, name: 'Tríceps corda', muscleGroup: MuscleGroup.arms);

const _catalog = [_crucifixo, _supino, _triceps];

const _savedWorkout = Workout(id: 9, name: 'Treino A');

void main() {
  late _MockGetData getData;
  late _MockSaveWorkout saveWorkout;

  setUpAll(() => registerFallbackValue(const WorkoutDraft()));

  setUp(() {
    getData = _MockGetData();
    saveWorkout = _MockSaveWorkout();

    when(() => getData(workoutId: any(named: 'workoutId')))
        .thenAnswer((_) async => const WorkoutEditorData(catalog: _catalog, draft: WorkoutDraft()));
    when(() => saveWorkout(any(), workoutId: any(named: 'workoutId')))
        .thenAnswer((_) async => _savedWorkout);
  });

  Future<WorkoutEditorCubit> loadedCubit() async {
    final cubit = WorkoutEditorCubit(getData, saveWorkout);
    await cubit.load();
    return cubit;
  }

  List<WorkoutExerciseDraft> exercisesOf(WorkoutEditorCubit cubit) => cubit.state.draft.exercises;

  test('carrega o catálogo e começa sem alterações', () async {
    final cubit = await loadedCubit();

    expect(cubit.state.status, WorkoutEditorStatus.ready);
    expect(cubit.state.catalog, _catalog);
    expect(cubit.state.isEditing, isFalse);
    expect(cubit.state.hasUnsavedChanges, isFalse);
  });

  test('mostra a falha ao abrir e tenta de novo', () async {
    when(() => getData(workoutId: any(named: 'workoutId')))
        .thenThrow(const NetworkException('Sem conexão.'));

    final cubit = WorkoutEditorCubit(getData, saveWorkout);
    await cubit.load(workoutId: 4);

    expect(cubit.state.status, WorkoutEditorStatus.failure);
    expect(cubit.state.errorMessage, 'Sem conexão.');

    when(() => getData(workoutId: any(named: 'workoutId')))
        .thenAnswer((_) async => const WorkoutEditorData(catalog: _catalog, draft: WorkoutDraft()));
    await cubit.retry();

    expect(cubit.state.status, WorkoutEditorStatus.ready);
    verify(() => getData(workoutId: 4)).called(2);
  });

  test('adiciona exercícios no fim com as séries padrão', () async {
    final cubit = await loadedCubit();

    cubit.addExercises([_supino, _triceps]);

    expect(exercisesOf(cubit).map((exercise) => exercise.exerciseId), [1, 3]);
    expect(exercisesOf(cubit).first.sets, List.filled(3, const WorkoutSetDraft()));
    expect(exercisesOf(cubit).first.sets.first.reps, 10);
    expect(exercisesOf(cubit).first.sets.first.restDuration, const Duration(seconds: 60));
    expect(cubit.state.hasUnsavedChanges, isTrue);
  });

  test('nova série copia a última; a última série não pode ser removida', () async {
    final cubit = await loadedCubit()
      ..addExercises([_supino]);
    final localId = exercisesOf(cubit).single.localId;
    const heavy = WorkoutSetDraft(reps: 6, targetWeight: 60, restDuration: Duration(minutes: 2));

    cubit
      ..updateSet(localId, 2, heavy)
      ..addSet(localId);

    expect(exercisesOf(cubit).single.sets, [
      const WorkoutSetDraft(),
      const WorkoutSetDraft(),
      heavy,
      heavy,
    ]);

    for (var i = 0; i < 5; i++) {
      cubit.removeSet(localId, 0);
    }

    expect(exercisesOf(cubit).single.sets, [heavy]);
  });

  test('aplica os valores a todas as séries do exercício', () async {
    final cubit = await loadedCubit()
      ..addExercises([_supino, _crucifixo]);
    final supino = exercisesOf(cubit).first.localId;
    const set = WorkoutSetDraft(reps: 12, targetWeight: 20);

    cubit.updateSet(supino, 0, set, applyToAll: true);

    expect(exercisesOf(cubit).first.sets, List.filled(3, set));
    expect(exercisesOf(cubit).last.sets, List.filled(3, const WorkoutSetDraft()));
  });

  test('reordena e remove exercícios', () async {
    final cubit = await loadedCubit()
      ..addExercises([_supino, _crucifixo, _triceps])
      ..moveExercise(2, 0);

    expect(exercisesOf(cubit).map((exercise) => exercise.exerciseId), [3, 1, 2]);

    cubit.removeExercise(exercisesOf(cubit)[1].localId);

    expect(exercisesOf(cubit).map((exercise) => exercise.exerciseId), [3, 2]);
  });

  test('desfazer as alterações volta a não ter nada pendente', () async {
    final cubit = await loadedCubit()
      ..nameChanged('Treino A')
      ..nameChanged('');

    expect(cubit.state.hasUnsavedChanges, isFalse);
  });

  test('não salva sem nome e sem exercícios', () async {
    final cubit = await loadedCubit();

    await cubit.save();

    expect(cubit.state.fieldError(WorkoutEditorCubit.nameField), 'Dê um nome para a rotina.');
    expect(cubit.state.exercisesError, 'Adicione ao menos um exercício à rotina.');
    verifyNever(() => saveWorkout(any(), workoutId: any(named: 'workoutId')));

    cubit
      ..nameChanged('Treino A')
      ..addExercises([_supino]);

    expect(cubit.state.fieldError(WorkoutEditorCubit.nameField), isNull);
    expect(cubit.state.exercisesError, isNull);
  });

  test('salva a rotina nova e marca como salva', () async {
    final cubit = await loadedCubit()
      ..nameChanged('Treino A')
      ..descriptionChanged('Peito e tríceps')
      ..addExercises([_supino]);

    final states = <WorkoutEditorState>[];
    final subscription = cubit.stream.listen(states.add);
    await cubit.save();
    await pumpEventQueue();
    await subscription.cancel();

    expect(states.map((state) => state.isSaving), [true, false]);
    expect(cubit.state.isSaved, isTrue);
    expect(cubit.state.hasUnsavedChanges, isFalse);

    final draft =
        verify(() => saveWorkout(captureAny(), workoutId: null)).captured.single as WorkoutDraft;
    expect(draft.name, 'Treino A');
    expect(draft.description, 'Peito e tríceps');
    expect(draft.exercises.single.exerciseId, 1);
  });

  test('na edição, salva na rotina existente', () async {
    when(() => getData(workoutId: 9)).thenAnswer(
      (_) async => const WorkoutEditorData(
        catalog: _catalog,
        draft: WorkoutDraft(
          name: 'Treino A',
          exercises: [
            WorkoutExerciseDraft(
              localId: 0,
              exerciseId: 1,
              exercise: _supino,
              sets: [WorkoutSetDraft()],
            ),
          ],
        ),
      ),
    );

    final cubit = WorkoutEditorCubit(getData, saveWorkout);
    await cubit.load(workoutId: 9);
    cubit.addExercises([_triceps]);
    await cubit.save();

    expect(cubit.state.isEditing, isTrue);
    expect(cubit.state.isSaved, isTrue);
    // O novo exercício não pode reaproveitar o id local do que já existia.
    expect(exercisesOf(cubit).map((exercise) => exercise.localId).toSet(), hasLength(2));
    verify(() => saveWorkout(any(), workoutId: 9)).called(1);
  });

  test('distribui os erros de validação da API', () async {
    when(() => saveWorkout(any(), workoutId: any(named: 'workoutId'))).thenThrow(
      const ValidationException(
        'Um ou mais erros de validação ocorreram.',
        errors: {
          'Name': ['O nome do treino deve ter no máximo 150 caracteres.'],
          'Exercises[0].Sets[0].Reps': ['A quantidade de repetições deve ser maior que zero.'],
        },
      ),
    );

    final cubit = await loadedCubit()
      ..nameChanged('Treino A')
      ..addExercises([_supino]);
    await cubit.save();

    expect(cubit.state.isSaving, isFalse);
    expect(cubit.state.isSaved, isFalse);
    expect(
      cubit.state.fieldError(WorkoutEditorCubit.nameField),
      'O nome do treino deve ter no máximo 150 caracteres.',
    );
    expect(cubit.state.saveError, 'A quantidade de repetições deve ser maior que zero.');
  });

  test('mostra falhas que não são de validação como mensagem geral', () async {
    when(() => saveWorkout(any(), workoutId: any(named: 'workoutId')))
        .thenThrow(const NetworkException('Sem conexão.'));

    final cubit = await loadedCubit()
      ..nameChanged('Treino A')
      ..addExercises([_supino]);
    await cubit.save();

    expect(cubit.state.saveError, 'Sem conexão.');
    expect(cubit.state.hasUnsavedChanges, isTrue);
  });
}
