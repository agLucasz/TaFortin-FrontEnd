import 'package:get_it/get_it.dart';

import 'data/datasources/diet_remote_data_source.dart';
import 'data/repositories/diet_repository_impl.dart';
import 'domain/repositories/diet_repository.dart';
import 'domain/usecases/delete_food_log_usecase.dart';
import 'domain/usecases/delete_meal_plan_usecase.dart';
import 'domain/usecases/get_daily_nutrition_usecase.dart';
import 'domain/usecases/get_meal_plan_editor_data_usecase.dart';
import 'domain/usecases/log_food_usecase.dart';
import 'domain/usecases/save_meal_plan_usecase.dart';
import 'domain/usecases/search_foods_usecase.dart';
import 'domain/usecases/watch_diet_changes_usecase.dart';
import 'presentation/cubits/diet_cubit.dart';
import 'presentation/cubits/meal_plan_editor_cubit.dart';

void registerDietDependencies(GetIt sl) {
  sl
    // Data
    ..registerLazySingleton(() => DietRemoteDataSource(sl()))
    ..registerLazySingleton<DietRepository>(() => DietRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => GetDailyNutritionUseCase(sl()))
    ..registerLazySingleton(() => GetMealPlanEditorDataUseCase(sl()))
    ..registerLazySingleton(() => SaveMealPlanUseCase(sl()))
    ..registerLazySingleton(() => DeleteMealPlanUseCase(sl()))
    ..registerLazySingleton(() => SearchFoodsUseCase(sl()))
    ..registerLazySingleton(() => LogFoodUseCase(sl()))
    ..registerLazySingleton(() => DeleteFoodLogUseCase(sl()))
    ..registerLazySingleton(() => WatchDietChangesUseCase(sl()))
    // Presentation
    ..registerFactory(() => DietCubit(sl(), sl(), sl(), sl(), sl(), sl()))
    ..registerFactory(() => MealPlanEditorCubit(sl(), sl(), sl()));
}
