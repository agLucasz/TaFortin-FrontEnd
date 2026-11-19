import 'package:get_it/get_it.dart';

import 'data/datasources/workout_remote_data_source.dart';
import 'data/repositories/workout_repository_impl.dart';
import 'domain/repositories/workout_repository.dart';
import 'domain/usecases/delete_workout_usecase.dart';
import 'domain/usecases/get_workout_editor_data_usecase.dart';
import 'domain/usecases/get_workouts_usecase.dart';
import 'domain/usecases/save_workout_usecase.dart';
import 'domain/usecases/watch_workout_changes_usecase.dart';
import 'presentation/cubits/workout_editor_cubit.dart';
import 'presentation/cubits/workouts_cubit.dart';

void registerWorkoutsDependencies(GetIt sl) {
  sl
    // Data
    ..registerLazySingleton(() => WorkoutRemoteDataSource(sl()))
    ..registerLazySingleton<WorkoutRepository>(() => WorkoutRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => GetWorkoutsUseCase(sl()))
    ..registerLazySingleton(() => GetWorkoutEditorDataUseCase(sl(), sl()))
    ..registerLazySingleton(() => SaveWorkoutUseCase(sl()))
    ..registerLazySingleton(() => DeleteWorkoutUseCase(sl()))
    ..registerLazySingleton(() => WatchWorkoutChangesUseCase(sl()))
    // Presentation
    ..registerFactory(() => WorkoutsCubit(sl(), sl(), sl()))
    ..registerFactory(() => WorkoutEditorCubit(sl(), sl()));
}
