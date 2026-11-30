import 'dart:async';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/meal_plan_draft.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/nutrition_targets.dart';
import '../../domain/repositories/diet_repository.dart';
import '../datasources/diet_remote_data_source.dart';
import '../models/log_food_request.dart';
import '../models/save_meal_plan_request.dart';

class DietRepositoryImpl implements DietRepository {
  DietRepositoryImpl(this._remoteDataSource);

  final DietRemoteDataSource _remoteDataSource;

  // Singleton no `get_it`: vive enquanto o app estiver aberto.
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<DailyNutrition> getDailyNutrition(DateTime date) async {
    return (await _remoteDataSource.getDailyNutrition(date)).toEntity();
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
  Future<MealPlan> createMealPlan(MealPlanDraft draft) async {
    final model = await _remoteDataSource.createMealPlan(SaveMealPlanRequest(draft));
    _changes.add(null);
    return model.toEntity();
  }

  @override
  Future<MealPlan> updateMealPlan(MealPlanDraft draft) async {
    final model = await _remoteDataSource.updateMealPlan(SaveMealPlanRequest(draft));
    _changes.add(null);
    return model.toEntity();
  }

  @override
  Future<void> deleteMealPlan() async {
    await _remoteDataSource.deleteMealPlan();
    _changes.add(null);
  }

  @override
  Future<List<Food>> searchFoods(String query) async {
    final models = await _remoteDataSource.searchFoods(query);
    return [for (final model in models) model.toEntity()];
  }

  @override
  Future<List<FoodLog>> logFoods({
    required DateTime date,
    required MealType mealType,
    required List<FoodPortion> portions,
  }) async {
    final models = await _remoteDataSource.logFoods(
      LogFoodRequest(date: date, mealType: mealType, portions: portions),
    );

    return [for (final model in models) ?model.toEntity()];
  }

  @override
  Future<void> deleteFoodLog(int id) => _remoteDataSource.deleteFoodLog(id);
}
