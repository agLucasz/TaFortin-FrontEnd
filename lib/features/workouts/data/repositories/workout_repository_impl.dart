import 'dart:async';

import '../../domain/entities/workout.dart';
import '../../domain/entities/workout_draft.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/repositories/workout_repository.dart';
import '../datasources/workout_remote_data_source.dart';
import '../models/save_workout_request.dart';
import '../models/workout_session_model.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  WorkoutRepositoryImpl(this._remoteDataSource);

  final WorkoutRemoteDataSource _remoteDataSource;

  // Singleton no `get_it`: vive enquanto o app estiver aberto.
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<Workout>> getWorkouts() async {
    final models = await _remoteDataSource.getWorkouts();

    // A API devolve do mais recente para o mais antigo; a rotina segue a
    // ordem de criação (A, B, C...).
    return [for (final model in models) model.toEntity()]..sort((a, b) => a.id.compareTo(b.id));
  }

  @override
  Future<Workout> getWorkout(int id) async {
    return (await _remoteDataSource.getWorkout(id)).toEntity();
  }

  @override
  Future<Workout> createWorkout(WorkoutDraft draft) async {
    final model = await _remoteDataSource.createWorkout(SaveWorkoutRequest(draft));
    _changes.add(null);
    return model.toEntity();
  }

  @override
  Future<Workout> updateWorkout(int id, WorkoutDraft draft) async {
    final model = await _remoteDataSource.updateWorkout(id, SaveWorkoutRequest(draft));
    _changes.add(null);
    return model.toEntity();
  }

  @override
  Future<void> deleteWorkout(int id) async {
    await _remoteDataSource.deleteWorkout(id);
    _changes.add(null);
  }

  @override
  Future<List<WorkoutSession>> getSessions() async {
    final models = await _remoteDataSource.getSessions();
    return [for (final model in models) model.toEntity()];
  }

  @override
  Future<WorkoutSession> startSession(int workoutId) async {
    return (await _remoteDataSource.startSession(workoutId)).toEntity();
  }

  @override
  Future<WorkoutSessionSet> addSet({
    required int sessionId,
    required int sessionExerciseId,
    required int setNumber,
    required int reps,
    required double weight,
  }) async {
    final model = await _remoteDataSource.addSet(
      sessionId,
      AddWorkoutSetRequest(
        workoutSessionExerciseId: sessionExerciseId,
        setNumber: setNumber,
        actualReps: reps,
        actualWeight: weight,
      ),
    );
    return model.toEntity();
  }

  @override
  Future<WorkoutSession> finishSession(int sessionId) async {
    return (await _remoteDataSource.finishSession(sessionId)).toEntity();
  }
}
