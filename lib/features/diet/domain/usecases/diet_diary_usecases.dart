import 'copy_food_logs_usecase.dart';
import 'delete_food_log_usecase.dart';
import 'delete_meal_plan_usecase.dart';
import 'delete_water_log_usecase.dart';
import 'log_food_usecase.dart';
import 'log_water_usecase.dart';
import 'update_food_log_usecase.dart';

/// Ações da aba Dieta que alteram o diário, a água e o plano.
class DietDiaryUseCases {
  const DietDiaryUseCases({
    required this.logFood,
    required this.updateFoodLog,
    required this.deleteFoodLog,
    required this.copyFoodLogs,
    required this.logWater,
    required this.deleteWaterLog,
    required this.deleteMealPlan,
  });

  final LogFoodUseCase logFood;
  final UpdateFoodLogUseCase updateFoodLog;
  final DeleteFoodLogUseCase deleteFoodLog;
  final CopyFoodLogsUseCase copyFoodLogs;
  final LogWaterUseCase logWater;
  final DeleteWaterLogUseCase deleteWaterLog;
  final DeleteMealPlanUseCase deleteMealPlan;
}
