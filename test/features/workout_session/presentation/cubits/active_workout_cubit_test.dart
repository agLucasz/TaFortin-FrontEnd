import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/workout_session/domain/entities/rest_timer.dart';
import 'package:tafortin/features/workout_session/domain/entities/session_exercise.dart';
import 'package:tafortin/features/workout_session/domain/entities/workout_session_details.dart';
import 'package:tafortin/features/workout_session/domain/usecases/finish_workout_session_usecase.dart';
import 'package:tafortin/features/workout_session/domain/usecases/get_workout_session_details_usecase.dart';
import 'package:tafortin/features/workout_session/domain/usecases/log_workout_set_usecase.dart';
import 'package:tafortin/features/workout_session/presentation/cubits/active_workout_cubit.dart';
import 'package:tafortin/features/workout_session/presentation/cubits/active_workout_state.dart';
import 'package:tafortin/features/workouts/domain/entities/workout.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_session.dart';

class _MockGetDetails extends Mock implements GetWorkoutSessionDetailsUseCase {}

class _MockLogSet extends Mock implements LogWorkoutSetUseCase {}

class _MockFinish extends Mock implements FinishWorkoutSessionUseCase {}

final _now = DateTime(2026, 10, 30, 18, 30);

WorkoutSet _planned(int number, {int reps = 10, double weight = 40, int rest = 90}) => WorkoutSet(
  id: number,
  setNumber: number,
  reps: reps,
  targetWeight: weight,
  restDuration: Duration(seconds: rest),
);

WorkoutSessionSet _done(int number, {int reps = 10, double weight = 40}) =>
    WorkoutSessionSet(id: number, setNumber: number, reps: reps, weight: weight);

/// Supino: 1 de 2 séries feita. Crucifixo: concluído. Tríceps: não começado.
final _details = WorkoutSessionDetails(
  session: WorkoutSession(
    id: 10,
    workoutId: 1,
    startedAt: DateTime(2026, 10, 30, 18),
    status: WorkoutSessionStatus.inProgress,
  ),
  workoutName: 'Treino A',
  exercises: [
    SessionExercise(
      id: 100,
      exerciseId: 5,
      sequence: 1,
      plannedSets: [_planned(1), _planned(2, reps: 8, weight: 45, rest: 120)],
      loggedSets: [_done(1, weight: 42.5)],
    ),
    SessionExercise(
      id: 101,
      exerciseId: 6,
      sequence: 2,
      plannedSets: [_planned(1)],
      loggedSets: [_done(1)],
    ),
    SessionExercise(
      id: 102,
      exerciseId: 7,
      sequence: 3,
      plannedSets: [_planned(1, reps: 12, weight: 20, rest: 60)],
    ),
  ],
);

void main() {
  late _MockGetDetails getDetails;
  late _MockLogSet logSet;
  late _MockFinish finish;

  setUp(() {
    getDetails = _MockGetDetails();
    logSet = _MockLogSet();
    finish = _MockFinish();
    when(() => getDetails(10)).thenAnswer((_) async => _details);
  });

  ActiveWorkoutCubit buildCubit() =>
      ActiveWorkoutCubit(getDetails, logSet, finish, clock: () => _now);

  ActiveWorkoutState ready({int? current = 100}) => ActiveWorkoutState(
    status: ActiveWorkoutStatus.ready,
    details: _details,
    currentExerciseId: current,
  );

  void stubLogSet({required int setNumber, required int reps, required double weight}) {
    when(
      () => logSet(
        sessionId: 10,
        sessionExerciseId: any(named: 'sessionExerciseId'),
        setNumber: setNumber,
        reps: reps,
        weight: weight,
      ),
    ).thenAnswer((_) async => _done(setNumber, reps: reps, weight: weight));
  }

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'ao carregar, abre o primeiro exercício pendente',
    build: buildCubit,
    act: (cubit) => cubit.load(10),
    expect: () => [const ActiveWorkoutState(), ready()],
  );

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'falha ao carregar expõe a mensagem',
    setUp: () => when(() => getDetails(10)).thenThrow(const NetworkException('Sem conexão')),
    build: buildCubit,
    act: (cubit) => cubit.load(10),
    expect: () => [
      const ActiveWorkoutState(),
      const ActiveWorkoutState(status: ActiveWorkoutStatus.failure, errorMessage: 'Sem conexão'),
    ],
  );

  test('sugere o peso da última série feita e as repetições do plano', () async {
    final cubit = buildCubit();
    await cubit.load(10);

    expect(cubit.state.weightFor(cubit.state.currentExercise!), 42.5);
    expect(cubit.state.currentReps, 8);
    await cubit.close();
  });

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'concluir a última série do exercício registra, inicia o descanso e avança',
    setUp: () => stubLogSet(setNumber: 2, reps: 9, weight: 45),
    build: buildCubit,
    seed: ready,
    act: (cubit) {
      cubit
        ..adjustWeight(ActiveWorkoutCubit.weightStep)
        ..adjustReps(1);
      return cubit.completeSet();
    },
    skip: 3,
    expect: () => [
      isA<ActiveWorkoutState>()
          .having((s) => s.currentExerciseId, 'currentExerciseId', 102)
          .having((s) => s.repsDraft, 'repsDraft', isNull)
          .having((s) => s.weightOverrides, 'weightOverrides', isEmpty)
          .having((s) => s.isSavingSet, 'isSavingSet', isFalse)
          .having((s) => s.details!.exerciseById(100)!.isDone, 'supino concluído', isTrue)
          .having(
            (s) => s.rest,
            'rest',
            RestTimer(total: const Duration(seconds: 120), startedAt: _now),
          ),
    ],
    verify: (_) => verify(
      () => logSet(sessionId: 10, sessionExerciseId: 100, setNumber: 2, reps: 9, weight: 45),
    ).called(1),
  );

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'concluir a última série do treino encerra a execução sem descanso',
    setUp: () => stubLogSet(setNumber: 1, reps: 12, weight: 20),
    build: buildCubit,
    seed: () => ActiveWorkoutState(
      status: ActiveWorkoutStatus.ready,
      details: _details.withLoggedSet(100, _done(2)),
      currentExerciseId: 102,
    ),
    act: (cubit) => cubit.completeSet(),
    skip: 1,
    expect: () => [
      isA<ActiveWorkoutState>()
          .having((s) => s.currentExerciseId, 'currentExerciseId', isNull)
          .having((s) => s.rest, 'rest', isNull)
          .having((s) => s.details!.isAllDone, 'isAllDone', isTrue),
    ],
  );

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'erro ao registrar mantém a série e mostra a mensagem',
    setUp: () => when(
      () => logSet(
        sessionId: any(named: 'sessionId'),
        sessionExerciseId: any(named: 'sessionExerciseId'),
        setNumber: any(named: 'setNumber'),
        reps: any(named: 'reps'),
        weight: any(named: 'weight'),
      ),
    ).thenThrow(const ServerException()),
    build: buildCubit,
    seed: ready,
    act: (cubit) => cubit.completeSet(),
    expect: () => [
      ready().copyWith(isSavingSet: true),
      ready().copyWith(actionError: () => const ServerException().message),
    ],
  );

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'peso não fica negativo e repetições não ficam abaixo de 1',
    build: buildCubit,
    seed: () => ready(current: 102),
    act: (cubit) {
      for (var i = 0; i < 20; i++) {
        cubit
          ..adjustWeight(-ActiveWorkoutCubit.weightStep)
          ..adjustReps(-1);
      }
    },
    verify: (cubit) {
      expect(cubit.state.weightFor(cubit.state.currentExercise!), 0);
      expect(cubit.state.currentReps, 1);
    },
  );

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'pular vai para o próximo pendente, voltando ao início da lista',
    build: buildCubit,
    seed: () => ready(current: 102),
    act: (cubit) => cubit.skipExercise(),
    expect: () => [ready(current: 100)],
  );

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'não seleciona exercícios já concluídos',
    build: buildCubit,
    seed: ready,
    act: (cubit) => cubit.selectExercise(101),
    expect: () => <ActiveWorkoutState>[],
  );

  blocTest<ActiveWorkoutCubit, ActiveWorkoutState>(
    'finalizar marca a sessão como encerrada',
    setUp: () => when(() => finish(10)).thenAnswer(
      (_) async => WorkoutSession(
        id: 10,
        workoutId: 1,
        startedAt: _now,
        status: WorkoutSessionStatus.completed,
      ),
    ),
    build: buildCubit,
    seed: ready,
    act: (cubit) => cubit.finish(),
    expect: () => [ready().copyWith(isFinishing: true), ready().copyWith(isFinished: true)],
  );
}
