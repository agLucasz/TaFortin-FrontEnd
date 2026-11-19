import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/home/domain/usecases/get_home_overview_usecase.dart';
import 'package:tafortin/features/workouts/domain/entities/workout.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_session.dart';
import 'package:tafortin/features/workouts/domain/repositories/workout_repository.dart';

class _MockWorkoutRepository extends Mock implements WorkoutRepository {}

// Sexta-feira, 30/10/2026; a semana começa na segunda, 26/10.
final _now = DateTime(2026, 10, 30, 15);

Workout _workout(int id, String name) => Workout(id: id, name: name);

final _treinoA = _workout(1, 'Treino A');
final _treinoB = _workout(2, 'Treino B');
final _treinoC = _workout(3, 'Treino C');

WorkoutSession _session({
  required int id,
  required int workoutId,
  required DateTime startedAt,
  WorkoutSessionStatus status = WorkoutSessionStatus.completed,
}) {
  return WorkoutSession(
    id: id,
    workoutId: workoutId,
    startedAt: startedAt,
    finishedAt: status == WorkoutSessionStatus.completed
        ? startedAt.add(const Duration(hours: 1))
        : null,
    status: status,
  );
}

void main() {
  late _MockWorkoutRepository repository;
  late GetHomeOverviewUseCase useCase;

  setUp(() {
    repository = _MockWorkoutRepository();
    useCase = GetHomeOverviewUseCase(repository, clock: () => _now);
  });

  void stub({required List<Workout> workouts, List<WorkoutSession> sessions = const []}) {
    when(() => repository.getWorkouts()).thenAnswer((_) async => workouts);
    when(() => repository.getSessions()).thenAnswer((_) async => sessions);
  }

  test('sem rotinas não há treino do dia nem treino em andamento', () async {
    stub(workouts: []);

    final overview = await useCase();

    expect(overview.nextWorkout, isNull);
    expect(overview.activeWorkout, isNull);
    expect(overview.trainedWeekdays, isEmpty);
  });

  test('sem histórico o treino do dia é a primeira rotina', () async {
    stub(workouts: [_treinoA, _treinoB, _treinoC]);

    expect((await useCase()).nextWorkout, _treinoA);
  });

  test('o treino do dia é o seguinte ao último concluído', () async {
    stub(
      workouts: [_treinoA, _treinoB, _treinoC],
      sessions: [
        _session(id: 1, workoutId: 1, startedAt: DateTime(2026, 10, 27, 8)),
        _session(id: 2, workoutId: 2, startedAt: DateTime(2026, 10, 28, 8)),
      ],
    );

    expect((await useCase()).nextWorkout, _treinoC);
  });

  test('a rotação volta para o início depois da última rotina', () async {
    stub(
      workouts: [_treinoA, _treinoB, _treinoC],
      sessions: [_session(id: 1, workoutId: 3, startedAt: DateTime(2026, 10, 29, 8))],
    );

    expect((await useCase()).nextWorkout, _treinoA);
  });

  test('sessões abandonadas não avançam a rotação', () async {
    stub(
      workouts: [_treinoA, _treinoB],
      sessions: [
        _session(id: 1, workoutId: 1, startedAt: DateTime(2026, 10, 27, 8)),
        _session(
          id: 2,
          workoutId: 2,
          startedAt: DateTime(2026, 10, 28, 8),
          status: WorkoutSessionStatus.abandoned,
        ),
      ],
    );

    expect((await useCase()).nextWorkout, _treinoB);
  });

  test('expõe o treino em andamento mais recente', () async {
    final inProgress = _session(
      id: 3,
      workoutId: 2,
      startedAt: DateTime(2026, 10, 30, 14),
      status: WorkoutSessionStatus.inProgress,
    );
    stub(
      workouts: [_treinoA, _treinoB],
      sessions: [
        _session(id: 1, workoutId: 1, startedAt: DateTime(2026, 10, 29, 8)),
        inProgress,
      ],
    );

    final overview = await useCase();

    expect(overview.activeWorkout?.session, inProgress);
    expect(overview.activeWorkout?.workout, _treinoB);
  });

  test('ignora sessões de rotinas que foram excluídas', () async {
    stub(
      workouts: [_treinoA],
      sessions: [
        _session(
          id: 1,
          workoutId: 99,
          startedAt: DateTime(2026, 10, 30, 14),
          status: WorkoutSessionStatus.inProgress,
        ),
      ],
    );

    final overview = await useCase();

    expect(overview.activeWorkout, isNull);
    expect(overview.nextWorkout, _treinoA);
  });

  test('marca os dias com treino concluído a partir de segunda-feira', () async {
    stub(
      workouts: [_treinoA, _treinoB],
      sessions: [
        _session(id: 1, workoutId: 1, startedAt: DateTime(2026, 10, 25, 8)), // domingo anterior
        _session(id: 2, workoutId: 2, startedAt: DateTime(2026, 10, 26, 8)),
        _session(id: 3, workoutId: 1, startedAt: DateTime(2026, 10, 29, 8)),
        _session(
          id: 4,
          workoutId: 2,
          startedAt: DateTime(2026, 10, 30, 8),
          status: WorkoutSessionStatus.inProgress,
        ),
      ],
    );

    // O domingo anterior fica de fora e o treino em andamento não conta.
    expect((await useCase()).trainedWeekdays, {DateTime.monday, DateTime.thursday});
  });

  test('propaga falhas da API', () async {
    when(() => repository.getWorkouts()).thenThrow(const NetworkException());
    when(() => repository.getSessions()).thenAnswer((_) async => []);

    expect(useCase(), throwsA(isA<NetworkException>()));
  });
}
