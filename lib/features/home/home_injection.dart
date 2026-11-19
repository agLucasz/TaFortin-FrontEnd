import 'package:get_it/get_it.dart';

import 'domain/usecases/get_home_overview_usecase.dart';
import 'presentation/cubits/home_cubit.dart';

void registerHomeDependencies(GetIt sl) {
  sl
    // Domain
    ..registerLazySingleton(() => GetHomeOverviewUseCase(sl()))
    // Presentation
    ..registerFactory(() => HomeCubit(sl(), sl(), sl()));
}
