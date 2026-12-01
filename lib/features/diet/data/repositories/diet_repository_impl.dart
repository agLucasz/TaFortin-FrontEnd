import 'dart:async';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/food_draft.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/meal_plan_draft.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/nutrition_history.dart';
import '../../domain/entities/nutrition_targets.dart';
import '../../domain/repositories/diet_repository.dart';
import '../datasources/diet_remote_data_source.dart';
import '../models/generate_meal_plan_request.dart';
import '../models/log_food_request.dart';
import '../models/save_food_request.dart';
import '../models/save_meal_plan_request.dart';

class DietRepositoryImpl implements DietRepository {
  DietRepositoryImpl(this._remoteDataSource);

  final DietRemoteDataSource _remoteDataSource;

  // Singleton no `get_it`: vive enquanto o app estiver aberto.
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  /// Executa uma alteração e avisa as telas que já carregaram a dieta.
  Future<T> _change<T>(Future<T> Function() action) async {
    final result = await action();
    _changes.add(null);
    return result;
  }

  @override
  Future<DailyNutrition> getDailyNutrition(DateTime date) async {
    return (await _remoteDataSource.getDailyNutrition(date)).toEntity();
  }

  @override
  Future<NutritionHistory> getHistory({required DateTime from, required DateTime to}) async {
    return (await _remoteDataSource.getHistory(from, to)).toEntity();
  }

  @override
  Future<MealPlan?> getMealPlan() async {
    try {
      return (await _remoteDataSource.getMealPlan()).toEntity();
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<NutritionTargets?> getSuggestedTargets() async {
    try {
      return (await _remoteDataSource.getSuggestedTargets()).toEntity();
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<MealPlan> createMealPlan(MealPlanDraft draft) => _change(
    () async => (await _remoteDataSource.createMealPlan(SaveMealPlanRequest(draft))).toEntity(),
  );

  @override
  Future<MealPlan> updateMealPlan(MealPlanDraft draft) => _change(
    () async => (await _remoteDataSource.updateMealPlan(SaveMealPlanRequest(draft))).toEntity(),
  );

  @override
  Future<void> deleteMealPlan() => _change(_remoteDataSource.deleteMealPlan);

  @override
  Future<MealPlan> generateMealPlan({
    required NutritionTargets targets,
    required List<MealType> mealTypes,
    String? preferences,
  }) async {
    final model = await _remoteDataSource.generateMealPlan(
      GenerateMealPlanRequest(targets: targets, mealTypes: mealTypes, preferences: preferences),
    );
    return model.toEntity();
  }

  @override
  Future<List<Food>> searchFoods(String query, {bool onlyMine = false}) async {
    final models = await _remoteDataSource.searchFoods(query, onlyMine: onlyMine);
    return [for (final model in models) model.toEntity()];
  }

  @override
  Future<Food> createFood(FoodDraft draft) =>
      _change(() async => (await _remoteDataSource.createFood(SaveFoodRequest(draft))).toEntity());

  @override
  Future<Food> updateFood(int id, FoodDraft draft) => _change(
    () async => (await _remoteDataSource.updateFood(id, SaveFoodRequest(draft))).toEntity(),
  );

  @override
  Future<void> deleteFood(int id) => _change(() => _remoteDataSource.deleteFood(id));

  @override
  Future<List<ExternalFood>> searchExternalFoods(String query) async {
    final models = await _remoteDataSource.searchExternalFoods(query);
    return [for (final model in models) model.toEntity()];
  }

  @override
  Future<Food> importExternalFood(String barcode) async {
    return (await _remoteDataSource.importExternalFood(barcode)).toEntity();
  }

  @override
  Future<List<FoodLog>> logFoods({
    required DateTime date,
    required MealType mealType,
    required List<FoodPortion> portions,
  }) => _change(() async {
    final models = await _remoteDataSource.logFoods(
      LogFoodRequest(date: date, mealType: mealType, portions: portions),
    );
    return [for (final model in models) ?model.toEntity()];
  });

  @override
  Future<FoodLog> updateFoodLog(int id, {required double quantity, required MealType mealType}) =>
      _change(() async {
        final model = await _remoteDataSource.updateFoodLog(
          id,
          quantity: quantity,
          mealType: mealType,
        );
        return model.toEntity() ?? (throw const ServerException());
      });

  @override
  Future<void> deleteFoodLog(int id) => _change(() => _remoteDataSource.deleteFoodLog(id));

  @override
  Future<List<FoodLog>> copyFoodLogs({
    required DateTime from,
    required DateTime to,
    MealType? mealType,
  }) async {
    final models = await _remoteDataSource.copyFoodLogs(from: from, to: to, mealType: mealType);
    final logs = [for (final model in models) ?model.toEntity()];

    // Nada copiado: nada mudou.
    if (logs.isNotEmpty) {
      _changes.add(null);
    }
    return logs;
  }

  @override
  Future<void> logWater({required DateTime date, required int amount}) =>
      _change(() => _remoteDataSource.logWater(date: date, amount: amount));

  @override
  Future<void> deleteWaterLog(int id) => _change(() => _remoteDataSource.deleteWaterLog(id));
}
