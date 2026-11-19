import '../../../../core/utils/date_utils.dart';
import '../../../workouts/domain/entities/workout.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';
import '../entities/home_overview.dart';

/// Monta o resumo da home:
/// - treino em andamento: a sessão `InProgress` mais recente;
/// - treino do dia: as rotinas se revezam na ordem de criação (A → B → C → A),
///   e o próximo é o que vem depois do último treino concluído;
/// - semana: dias, desde segunda-feira, com algum treino concluído.
class GetHomeOverviewUseCase {
  GetHomeOverviewUseCase(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final WorkoutRepository _repository;
  final DateTime Function() _clock;

  Future<HomeOverview> call() async {
    late final List<Workout> routine;
    late final List<WorkoutSession> sessions;

    await Future.wait([
      _repository.getWorkouts().then((value) => routine = value),
      _repository.getSessions().then((value) => sessions = value),
    ]);

    final workoutsById = {for (final workout in routine) workout.id: workout};

    // Ignora sessões de rotinas que não existem mais.
    final relevantSessions =
        sessions.where((session) => workoutsById.containsKey(session.workoutId)).toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

    final activeSession = relevantSessions.where((s) => s.isInProgress).firstOrNull;
    final lastCompleted = relevantSessions.where((s) => s.isCompleted).firstOrNull;

    return HomeOverview(
      routine: routine,
      trainedWeekdays: _trainedWeekdays(relevantSessions),
      activeWorkout: activeSession == null
          ? null
          : ActiveWorkout(session: activeSession, workout: workoutsById[activeSession.workoutId]!),
      nextWorkout: _resolveNextWorkout(routine, lastCompleted),
    );
  }

  Workout? _resolveNextWorkout(List<Workout> routine, WorkoutSession? lastCompleted) {
    if (routine.isEmpty) {
      return null;
    }
    if (lastCompleted == null) {
      return routine.first;
    }

    final lastIndex = routine.indexWhere((workout) => workout.id == lastCompleted.workoutId);
    return routine[(lastIndex + 1) % routine.length];
  }

  Set<int> _trainedWeekdays(List<WorkoutSession> sessions) {
    final weekStart = AppDateUtils.startOfWeek(_clock());

    return {
      for (final session in sessions)
        if (session.isCompleted && !(session.finishedAt ?? session.startedAt).isBefore(weekStart))
          (session.finishedAt ?? session.startedAt).toLocal().weekday,
    };
  }
}
