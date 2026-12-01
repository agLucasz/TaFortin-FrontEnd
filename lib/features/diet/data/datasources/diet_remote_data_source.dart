import '../../../../core/network/api_client.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/meal_type.dart';
import '../models/daily_nutrition_model.dart';
import '../models/food_model.dart';
import '../models/generate_meal_plan_request.dart';
import '../models/log_food_request.dart';
import '../models/meal_plan_model.dart';
import '../models/nutrition_history_model.dart';
import '../models/nutrition_targets_model.dart';
import '../models/save_food_request.dart';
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

  Future<NutritionHistoryModel> getHistory(DateTime from, DateTime to) async {
    final data = await _client.get(
      'foodlogs/history',
      queryParameters: {'from': AppDateUtils.toApiDate(from), 'to': AppDateUtils.toApiDate(to)},
    );
    return NutritionHistoryModel.fromJson(data as Map<String, dynamic>);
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

  /// Lança `ForbiddenException` para quem não é Premium.
  Future<MealPlanModel> generateMealPlan(GenerateMealPlanRequest request) async {
    final data = await _client.post('mealplans/generate', data: request.toJson());
    return MealPlanModel.fromJson(data as Map<String, dynamic>);
  }

  Future<List<FoodModel>> searchFoods(String query, {bool onlyMine = false}) async {
    final data = await _client.get(
      'foods',
      queryParameters: {
        if (query.isNotEmpty) 'search': query,
        if (onlyMine) 'onlyMine': true,
        'take': _searchPageSize,
      },
    );

    return [for (final item in data as List) FoodModel.fromJson(item as Map<String, dynamic>)];
  }

  Future<FoodModel> createFood(SaveFoodRequest request) async {
    final data = await _client.post('foods', data: request.toJson());
    return FoodModel.fromJson(data as Map<String, dynamic>);
  }

  Future<FoodModel> updateFood(int id, SaveFoodRequest request) async {
    final data = await _client.put('foods/$id', data: request.toJson());
    return FoodModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteFood(int id) => _client.delete('foods/$id');

  Future<List<ExternalFoodModel>> searchExternalFoods(String query) async {
    final data = await _client.get('foods/external', queryParameters: {'search': query});

    return [
      for (final item in data as List) ExternalFoodModel.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// Lança `NotFoundException` quando o produto não existe ou não tem tabela nutricional.
  Future<FoodModel> importExternalFood(String barcode) async {
    final data = await _client.post('foods/external/$barcode');
    return FoodModel.fromJson(data as Map<String, dynamic>);
  }

  Future<List<FoodLogModel>> logFoods(LogFoodRequest request) async {
    final data = await _client.post('foodlogs', data: request.toJson());

    return [for (final item in data as List) FoodLogModel.fromJson(item as Map<String, dynamic>)];
  }

  Future<FoodLogModel> updateFoodLog(
    int id, {
    required double quantity,
    required MealType mealType,
  }) async {
    final data = await _client.put(
      'foodlogs/$id',
      data: {'quantity': quantity, 'mealType': mealType.apiValue},
    );
    return FoodLogModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteFoodLog(int id) => _client.delete('foodlogs/$id');

  Future<List<FoodLogModel>> copyFoodLogs({
    required DateTime from,
    required DateTime to,
    MealType? mealType,
  }) async {
    final data = await _client.post(
      'foodlogs/copy',
      data: {
        'fromDate': AppDateUtils.toApiDate(from),
        'toDate': AppDateUtils.toApiDate(to),
        'mealType': mealType?.apiValue,
      },
    );

    return [for (final item in data as List) FoodLogModel.fromJson(item as Map<String, dynamic>)];
  }

  Future<void> logWater({required DateTime date, required int amount}) async {
    await _client.post('waterlogs', data: {'date': AppDateUtils.toApiDate(date), 'amount': amount});
  }

  Future<void> deleteWaterLog(int id) => _client.delete('waterlogs/$id');
}
