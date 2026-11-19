import 'package:get_it/get_it.dart';

import 'domain/usecases/finish_workout_session_usecase.dart';
import 'domain/usecases/get_workout_session_details_usecase.dart';
import 'domain/usecases/log_workout_set_usecase.dart';
import 'domain/usecases/start_workout_session_usecase.dart';
import 'presentation/cubits/active_workout_cubit.dart';

void registerWorkoutSessionDependencies(GetIt sl) {
  sl
    // Domain
    ..registerLazySingleton(() => StartWorkoutSessionUseCase(sl()))
    ..registerLazySingleton(() => GetWorkoutSessionDetailsUseCase(sl(), sl()))
    ..registerLazySingleton(() => LogWorkoutSetUseCase(sl()))
    ..registerLazySingleton(() => FinishWorkoutSessionUseCase(sl()))
    // Presentation
    ..registerFactory(() => ActiveWorkoutCubit(sl(), sl(), sl()));
}
