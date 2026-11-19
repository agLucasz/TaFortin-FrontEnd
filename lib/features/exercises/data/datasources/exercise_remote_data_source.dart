import '../../../../core/network/api_client.dart';
import '../models/exercise_model.dart';

class ExerciseRemoteDataSource {
  const ExerciseRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<ExerciseModel>> getExercises() async {
    final data = await _client.get('exercises');
    return [for (final item in data as List) ExerciseModel.fromJson(item as Map<String, dynamic>)];
  }
}
