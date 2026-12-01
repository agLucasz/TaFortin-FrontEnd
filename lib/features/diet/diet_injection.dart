import 'package:get_it/get_it.dart';

import 'data/datasources/diet_remote_data_source.dart';
import 'data/repositories/diet_repository_impl.dart';
import 'domain/repositories/diet_repository.dart';
import 'domain/usecases/copy_food_logs_usecase.dart';
import 'domain/usecases/delete_food_log_usecase.dart';
import 'domain/usecases/delete_food_usecase.dart';
import 'domain/usecases/delete_meal_plan_usecase.dart';
import 'domain/usecases/delete_water_log_usecase.dart';
import 'domain/usecases/diet_diary_usecases.dart';
import 'domain/usecases/food_search_usecases.dart';
import 'domain/usecases/generate_meal_plan_usecase.dart';
import 'domain/usecases/get_daily_nutrition_usecase.dart';
import 'domain/usecases/get_meal_plan_editor_data_usecase.dart';
import 'domain/usecases/get_my_foods_usecase.dart';
import 'domain/usecases/get_nutrition_history_usecase.dart';
import 'domain/usecases/import_external_food_usecase.dart';
import 'domain/usecases/log_food_usecase.dart';
import 'domain/usecases/log_water_usecase.dart';
import 'domain/usecases/save_food_usecase.dart';
import 'domain/usecases/save_meal_plan_usecase.dart';
import 'domain/usecases/search_external_foods_usecase.dart';
import 'domain/usecases/search_foods_usecase.dart';
import 'domain/usecases/update_food_log_usecase.dart';
import 'domain/usecases/watch_diet_changes_usecase.dart';
import 'presentation/cubits/diet_cubit.dart';
import 'presentation/cubits/food_editor_cubit.dart';
import 'presentation/cubits/meal_plan_editor_cubit.dart';
import 'presentation/cubits/my_foods_cubit.dart';
import 'presentation/cubits/nutrition_history_cubit.dart';

void registerDietDependencies(GetIt sl) {
  sl
    // Data
    ..registerLazySingleton(() => DietRemoteDataSource(sl()))
    ..registerLazySingleton<DietRepository>(() => DietRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => GetDailyNutritionUseCase(sl()))
    ..registerLazySingleton(() => GetNutritionHistoryUseCase(sl()))
    ..registerLazySingleton(() => GetMealPlanEditorDataUseCase(sl()))
    ..registerLazySingleton(() => SaveMealPlanUseCase(sl()))
    ..registerLazySingleton(() => DeleteMealPlanUseCase(sl()))
    ..registerLazySingleton(() => GenerateMealPlanUseCase(sl()))
    ..registerLazySingleton(() => SearchFoodsUseCase(sl()))
    ..registerLazySingleton(() => SearchExternalFoodsUseCase(sl()))
    ..registerLazySingleton(() => ImportExternalFoodUseCase(sl()))
    ..registerLazySingleton(() => FoodSearchUseCases(sl(), sl(), sl()))
    ..registerLazySingleton(() => GetMyFoodsUseCase(sl()))
    ..registerLazySingleton(() => SaveFoodUseCase(sl()))
    ..registerLazySingleton(() => DeleteFoodUseCase(sl()))
    ..registerLazySingleton(() => LogFoodUseCase(sl()))
    ..registerLazySingleton(() => UpdateFoodLogUseCase(sl()))
    ..registerLazySingleton(() => DeleteFoodLogUseCase(sl()))
    ..registerLazySingleton(() => CopyFoodLogsUseCase(sl()))
    ..registerLazySingleton(() => LogWaterUseCase(sl()))
    ..registerLazySingleton(() => DeleteWaterLogUseCase(sl()))
    ..registerLazySingleton(
      () => DietDiaryUseCases(
        logFood: sl(),
        updateFoodLog: sl(),
        deleteFoodLog: sl(),
        copyFoodLogs: sl(),
        logWater: sl(),
        deleteWaterLog: sl(),
        deleteMealPlan: sl(),
      ),
    )
    ..registerLazySingleton(() => WatchDietChangesUseCase(sl()))
    // Presentation
    ..registerFactory(() => DietCubit(sl(), sl(), sl(), sl()))
    ..registerFactory(() => MealPlanEditorCubit(sl(), sl(), sl(), sl()))
    ..registerFactory(() => MyFoodsCubit(sl(), sl(), sl()))
    ..registerFactory(() => FoodEditorCubit(sl()))
    ..registerFactory(() => NutritionHistoryCubit(sl()));
}
