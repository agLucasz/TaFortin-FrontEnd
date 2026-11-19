import 'package:equatable/equatable.dart';

import '../../../workouts/domain/entities/workout.dart';
import '../../../workouts/domain/entities/workout_session.dart';

/// Treino iniciado e ainda não finalizado.
class ActiveWorkout extends Equatable {
  const ActiveWorkout({required this.session, required this.workout});

  final WorkoutSession session;
  final Workout workout;

  int get completedExerciseCount => session.completedExerciseCount(workout);

  @override
  List<Object?> get props => [session, workout];
}

class HomeOverview extends Equatable {
  const HomeOverview({
    required this.routine,
    required this.trainedWeekdays,
    this.activeWorkout,
    this.nextWorkout,
  });

  /// Rotinas do usuário, na ordem em que se revezam.
  final List<Workout> routine;

  /// Dias desta semana com treino concluído (`DateTime.monday`...`sunday`).
  final Set<int> trainedWeekdays;

  /// Treino em andamento, se houver; tem prioridade sobre o [nextWorkout].
  final ActiveWorkout? activeWorkout;

  /// Próximo treino da rotação; `null` quando o usuário não tem rotinas.
  final Workout? nextWorkout;

  /// A API ainda não guarda uma meta semanal; até lá, a meta é completar a
  /// rotação uma vez por semana (um dia por rotina).
  int get weeklyGoal => routine.length.clamp(1, DateTime.daysPerWeek);

  @override
  List<Object?> get props => [routine, trainedWeekdays, activeWorkout, nextWorkout];
}
