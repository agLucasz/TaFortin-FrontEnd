import '../../../../core/errors/app_exception.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../exercises/domain/repositories/exercise_repository.dart';
import '../../../workouts/domain/entities/workout.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';
import '../entities/session_exercise.dart';
import '../entities/workout_session_details.dart';

/// Monta a sessão com o plano da rotina, os nomes do catálogo e o desempenho
/// do treino anterior de cada exercício.
class GetWorkoutSessionDetailsUseCase {
  const GetWorkoutSessionDetailsUseCase(this._workoutRepository, this._exerciseRepository);

  final WorkoutRepository _workoutRepository;
  final ExerciseRepository _exerciseRepository;

  Future<WorkoutSessionDetails> call(int sessionId) async {
    late final List<WorkoutSession> sessions;
    late final Map<int, Exercise> catalog;

    // O histórico já traz a sessão pedida e é usado para o "Anterior".
    await Future.wait([
      _workoutRepository.getSessions().then((value) => sessions = value),
      _loadCatalog().then((value) => catalog = value),
    ]);

    final session = sessions.where((item) => item.id == sessionId).firstOrNull;
    if (session == null) {
      throw const NotFoundException('Treino não encontrado.');
    }

    final workout = await _loadWorkout(session.workoutId);
    final history =
        sessions
            .where((item) => item.id != session.id && item.startedAt.isBefore(session.startedAt))
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

    return WorkoutSessionDetails(
      session: session,
      workoutName: workout?.name ?? 'Treino',
      workoutDescription: workout?.details,
      exercises: [
        for (final exercise in session.exercises)
          SessionExercise(
            id: exercise.id,
            exerciseId: exercise.exerciseId,
            sequence: exercise.sequence,
            exercise: catalog[exercise.exerciseId],
            plannedSets:
                workout
                    ?.planFor(exerciseId: exercise.exerciseId, sequence: exercise.sequence)
                    ?.sets ??
                const [],
            loggedSets: exercise.sets,
            previousSets: _previousSets(history, exercise.exerciseId),
          ),
      ],
    );
  }

  /// Sem o catálogo o treino ainda funciona, só sem nomes e instruções.
  Future<Map<int, Exercise>> _loadCatalog() async {
    try {
      return await _exerciseRepository.getExercisesById();
    } on AppException {
      return const {};
    }
  }

  /// A rotina pode ter sido excluída depois que a sessão começou.
  Future<Workout?> _loadWorkout(int workoutId) async {
    try {
      return await _workoutRepository.getWorkout(workoutId);
    } on NotFoundException {
      return null;
    }
  }

  List<WorkoutSessionSet> _previousSets(List<WorkoutSession> history, int exerciseId) {
    for (final session in history) {
      final match = session.exercises
          .where((item) => item.exerciseId == exerciseId && item.sets.isNotEmpty)
          .firstOrNull;
      if (match != null) {
        return match.sets;
      }
    }
    return const [];
  }
}
