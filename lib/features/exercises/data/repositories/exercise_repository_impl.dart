import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../datasources/exercise_remote_data_source.dart';

/// O catálogo é o mesmo para todos os usuários e muda raramente (sincronização
/// diária na API), então fica em memória depois da primeira busca.
class ExerciseRepositoryImpl implements ExerciseRepository {
  ExerciseRepositoryImpl(this._remoteDataSource);

  final ExerciseRemoteDataSource _remoteDataSource;
  Future<Map<int, Exercise>>? _cache;

  @override
  Future<Map<int, Exercise>> getExercisesById() => _cache ??= _load();

  Future<Map<int, Exercise>> _load() async {
    try {
      final models = await _remoteDataSource.getExercises();
      return {for (final model in models) model.exerciseId: model.toEntity()};
    } catch (_) {
      // Não guarda a falha: a próxima chamada tenta de novo.
      _cache = null;
      rethrow;
    }
  }
}
