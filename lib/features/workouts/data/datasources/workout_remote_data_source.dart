import '../../../../core/network/api_client.dart';
import '../models/save_workout_request.dart';
import '../models/workout_model.dart';
import '../models/workout_session_model.dart';

class WorkoutRemoteDataSource {
  const WorkoutRemoteDataSource(this._client);

  /// A API pagina as rotinas; um usuário não terá mais do que isso.
  static const _workoutsPageSize = 100;

  final ApiClient _client;

  Future<List<WorkoutModel>> getWorkouts() async {
    final data = await _client.get(
      'workouts',
      queryParameters: {'pageNumber': 1, 'pageSize': _workoutsPageSize},
    );

    return [for (final item in data as List) WorkoutModel.fromJson(item as Map<String, dynamic>)];
  }

  Future<WorkoutModel> getWorkout(int id) async {
    final data = await _client.get('workouts/$id');
    return WorkoutModel.fromJson(data as Map<String, dynamic>);
  }

  Future<WorkoutModel> createWorkout(SaveWorkoutRequest request) async {
    final data = await _client.post('workouts', data: request.toJson());
    return WorkoutModel.fromJson(data as Map<String, dynamic>);
  }

  Future<WorkoutModel> updateWorkout(int id, SaveWorkoutRequest request) async {
    final data = await _client.put('workouts/$id', data: request.toJson());
    return WorkoutModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteWorkout(int id) => _client.delete('workouts/$id');

  Future<List<WorkoutSessionModel>> getSessions() async {
    final data = await _client.get('workoutsessions');

    return [
      for (final item in data as List) WorkoutSessionModel.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<WorkoutSessionModel> startSession(int workoutId) async {
    final data = await _client.post('workoutsessions', data: {'workoutId': workoutId});
    return WorkoutSessionModel.fromJson(data as Map<String, dynamic>);
  }

  Future<WorkoutSessionSetModel> addSet(int sessionId, AddWorkoutSetRequest request) async {
    final data = await _client.post('workoutsessions/$sessionId/sets', data: request.toJson());
    return WorkoutSessionSetModel.fromJson(data as Map<String, dynamic>);
  }

  Future<WorkoutSessionModel> finishSession(int sessionId) async {
    final data = await _client.post('workoutsessions/$sessionId/finish');
    return WorkoutSessionModel.fromJson(data as Map<String, dynamic>);
  }
}
