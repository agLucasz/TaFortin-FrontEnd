import '../entities/workout.dart';
import '../entities/workout_draft.dart';
import '../entities/workout_session.dart';

abstract interface class WorkoutRepository {
  /// Avisa quando uma rotina é criada, alterada ou excluída, para que as telas
  /// que já carregaram as rotinas (home, lista) se atualizem.
  Stream<void> get changes;

  /// Rotinas do usuário logado, na ordem em que foram criadas.
  Future<List<Workout>> getWorkouts();

  Future<Workout> getWorkout(int id);

  Future<Workout> createWorkout(WorkoutDraft draft);

  /// Substitui nome, descrição, exercícios e séries da rotina.
  Future<Workout> updateWorkout(int id, WorkoutDraft draft);

  /// A API inativa a rotina; o histórico de sessões continua salvo.
  Future<void> deleteWorkout(int id);

  /// Histórico de sessões do usuário, com as séries registradas.
  Future<List<WorkoutSession>> getSessions();

  /// Começa uma sessão; a API já cria os exercícios a partir da rotina.
  Future<WorkoutSession> startSession(int workoutId);

  Future<WorkoutSessionSet> addSet({
    required int sessionId,
    required int sessionExerciseId,
    required int setNumber,
    required int reps,
    required double weight,
  });

  Future<WorkoutSession> finishSession(int sessionId);
}
