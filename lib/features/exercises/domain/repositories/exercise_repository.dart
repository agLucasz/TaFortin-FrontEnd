import '../entities/exercise.dart';

abstract interface class ExerciseRepository {
  /// Catálogo completo de exercícios, indexado pelo id.
  Future<Map<int, Exercise>> getExercisesById();
}
