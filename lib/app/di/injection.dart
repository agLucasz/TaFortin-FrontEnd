import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../core/config/env.dart';
import '../../core/network/api_client.dart';
import '../../core/network/auth_interceptor.dart';
import '../../features/auth/auth_injection.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/presentation/cubits/session_cubit.dart';
import '../../features/diet/diet_injection.dart';
import '../../features/exercises/exercises_injection.dart';
import '../../features/home/home_injection.dart';
import '../../features/profile/profile_injection.dart';
import '../../features/workout_session/workout_session_injection.dart';
import '../../features/workouts/workouts_injection.dart';

final sl = GetIt.instance;

void configureDependencies() {
  _registerCore();
  registerAuthDependencies(sl);
  registerExercisesDependencies(sl);
  registerWorkoutsDependencies(sl);
  registerWorkoutSessionDependencies(sl);
  registerDietDependencies(sl);
  registerHomeDependencies(sl);
  registerProfileDependencies(sl);
}

void _registerCore() {
  sl
    ..registerLazySingleton(() => const FlutterSecureStorage())
    ..registerLazySingleton(
      () =>
          Dio(
              BaseOptions(
                baseUrl: Env.apiBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                contentType: Headers.jsonContentType,
              ),
            )
            ..interceptors.add(
              AuthInterceptor(
                () async => (await sl<AuthLocalDataSource>().getSession())?.accessToken,
                onUnauthorized: () => sl<SessionCubit>().logout(),
              ),
            ),
    )
    ..registerLazySingleton(() => ApiClient(sl()));
}
