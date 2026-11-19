import 'package:get_it/get_it.dart';

import 'data/datasources/exercise_remote_data_source.dart';
import 'data/repositories/exercise_repository_impl.dart';
import 'domain/repositories/exercise_repository.dart';

void registerExercisesDependencies(GetIt sl) {
  sl
    // Data
    ..registerLazySingleton(() => ExerciseRemoteDataSource(sl()))
    ..registerLazySingleton<ExerciseRepository>(() => ExerciseRepositoryImpl(sl()));
}
