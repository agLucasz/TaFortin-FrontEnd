import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/workouts/domain/entities/workout.dart';
import 'package:tafortin/features/workouts/domain/usecases/delete_workout_usecase.dart';
import 'package:tafortin/features/workouts/domain/usecases/get_workouts_usecase.dart';
import 'package:tafortin/features/workouts/domain/usecases/watch_workout_changes_usecase.dart';
import 'package:tafortin/features/workouts/presentation/cubits/workouts_cubit.dart';
import 'package:tafortin/features/workouts/presentation/cubits/workouts_state.dart';

class _MockGetWorkouts extends Mock implements GetWorkoutsUseCase {}

class _MockDeleteWorkout extends Mock implements DeleteWorkoutUseCase {}

class _MockWatchChanges extends Mock implements WatchWorkoutChangesUseCase {}

const _treinoA = Workout(id: 1, name: 'Treino A');
const _treinoB = Workout(id: 2, name: 'Treino B');

void main() {
  late _MockGetWorkouts getWorkouts;
  late _MockDeleteWorkout deleteWorkout;
  late _MockWatchChanges watchChanges;
  late StreamController<void> changes;

  setUp(() {
    getWorkouts = _MockGetWorkouts();
    deleteWorkout = _MockDeleteWorkout();
    watchChanges = _MockWatchChanges();
    changes = StreamController<void>.broadcast();

    when(() => watchChanges()).thenAnswer((_) => changes.stream);
    when(() => getWorkouts()).thenAnswer((_) async => [_treinoA, _treinoB]);
  });

  tearDown(() => changes.close());

  WorkoutsCubit build() => WorkoutsCubit(getWorkouts, deleteWorkout, watchChanges);

  test('carrega as rotinas', () async {
    final cubit = build();
    await cubit.load();

    expect(cubit.state.status, WorkoutsStatus.success);
    expect(cubit.state.workouts, [_treinoA, _treinoB]);
    await cubit.close();
  });

  test('mantém a lista quando um recarregamento falha', () async {
    final cubit = build();
    await cubit.load();

    when(() => getWorkouts()).thenThrow(const NetworkException('Sem conexão.'));
    await cubit.load();

    expect(cubit.state.status, WorkoutsStatus.failure);
    expect(cubit.state.errorMessage, 'Sem conexão.');
    expect(cubit.state.workouts, [_treinoA, _treinoB]);
    await cubit.close();
  });

  test('recarrega quando uma rotina muda em outra tela', () async {
    final cubit = build();
    await cubit.load();

    when(() => getWorkouts()).thenAnswer((_) async => [_treinoA]);
    changes.add(null);
    await pumpEventQueue();

    expect(cubit.state.workouts, [_treinoA]);
    verify(() => getWorkouts()).called(2);
    await cubit.close();
  });

  test('exclui a rotina e tira da lista', () async {
    when(() => deleteWorkout(1)).thenAnswer((_) async {});
    final cubit = build();
    await cubit.load();

    final deleted = await cubit.delete(_treinoA);

    expect(deleted, isTrue);
    expect(cubit.state.deletingId, isNull);
    expect(cubit.state.workouts, [_treinoB]);
    await cubit.close();
  });

  test('mantém a rotina e mostra o erro quando a exclusão falha', () async {
    when(() => deleteWorkout(1)).thenThrow(const NotFoundException('Treino não encontrado.'));
    final cubit = build();
    await cubit.load();

    final deleted = await cubit.delete(_treinoA);

    expect(deleted, isFalse);
    expect(cubit.state.actionError, 'Treino não encontrado.');
    expect(cubit.state.workouts, [_treinoA, _treinoB]);
    await cubit.close();
  });
}
