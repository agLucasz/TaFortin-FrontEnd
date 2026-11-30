import '../../../../core/network/api_client.dart';
import '../../../../core/utils/date_utils.dart';
import '../models/daily_nutrition_model.dart';
import '../models/food_model.dart';
import '../models/log_food_request.dart';
import '../models/meal_plan_model.dart';
import '../models/nutrition_targets_model.dart';
import '../models/save_meal_plan_request.dart';

class DietRemoteDataSource {
  const DietRemoteDataSource(this._client);

  static const _myMealPlanPath = 'mealplans/me';

  /// Resultados por busca no catálogo (a API aceita até 100).
  static const _searchPageSize = 50;

  final ApiClient _client;

  Future<DailyNutritionModel> getDailyNutrition(DateTime date) async {
    final data = await _client.get(
      'foodlogs/daily',
      queryParameters: {'date': AppDateUtils.toApiDate(date)},
    );
    return DailyNutritionModel.fromJson(data as Map<String, dynamic>);
  }

  /// Lança `NotFoundException` enquanto o plano não existir.
  Future<MealPlanModel> getMealPlan() async {
    final data = await _client.get(_myMealPlanPath);
    return MealPlanModel.fromJson(data as Map<String, dynamic>);
  }

  /// Lança `NotFoundException` enquanto o cadastro do usuário não existir.
  Future<NutritionTargetsModel> getSuggestedTargets() async {
    final data = await _client.get('mealplans/suggested-targets');
    return NutritionTargetsModel.fromJson(data as Map<String, dynamic>);
  }

  Future<MealPlanModel> createMealPlan(SaveMealPlanRequest request) async {
    final data = await _client.post(_myMealPlanPath, data: request.toJson());
    return MealPlanModel.fromJson(data as Map<String, dynamic>);
  }

  Future<MealPlanModel> updateMealPlan(SaveMealPlanRequest request) async {
    final data = await _client.put(_myMealPlanPath, data: request.toJson());
    return MealPlanModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteMealPlan() => _client.delete(_myMealPlanPath);

  Future<List<FoodModel>> searchFoods(String query) async {
    final data = await _client.get(
      'foods',
      queryParameters: {if (query.isNotEmpty) 'search': query, 'take': _searchPageSize},
    );

    return [for (final item in data as List) FoodModel.fromJson(item as Map<String, dynamic>)];
  }

  Future<List<FoodLogModel>> logFoods(LogFoodRequest request) async {
    final data = await _client.post('foodlogs', data: request.toJson());

    return [for (final item in data as List) FoodLogModel.fromJson(item as Map<String, dynamic>)];
  }

  Future<void> deleteFoodLog(int id) => _client.delete('foodlogs/$id');
}
