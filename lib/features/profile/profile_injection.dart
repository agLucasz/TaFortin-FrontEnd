import 'package:get_it/get_it.dart';

import 'data/datasources/user_profile_remote_data_source.dart';
import 'data/repositories/user_profile_repository_impl.dart';
import 'domain/repositories/user_profile_repository.dart';
import 'domain/usecases/find_address_by_zip_code_usecase.dart';
import 'domain/usecases/get_my_profile_usecase.dart';
import 'domain/usecases/save_profile_usecase.dart';
import 'domain/usecases/watch_profile_changes_usecase.dart';
import 'presentation/cubits/profile_cubit.dart';
import 'presentation/cubits/profile_editor_cubit.dart';

void registerProfileDependencies(GetIt sl) {
  sl
    // Data
    ..registerLazySingleton(() => UserProfileRemoteDataSource(sl()))
    ..registerLazySingleton<UserProfileRepository>(() => UserProfileRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => GetMyProfileUseCase(sl()))
    ..registerLazySingleton(() => SaveProfileUseCase(sl()))
    ..registerLazySingleton(() => FindAddressByZipCodeUseCase(sl()))
    ..registerLazySingleton(() => WatchProfileChangesUseCase(sl()))
    // Presentation
    ..registerFactory(() => ProfileCubit(sl(), sl()))
    ..registerFactory(() => ProfileEditorCubit(sl(), sl(), sl()));
}
