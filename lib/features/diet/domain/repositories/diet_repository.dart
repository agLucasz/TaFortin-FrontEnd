import '../entities/daily_nutrition.dart';
import '../entities/food.dart';
import '../entities/food_draft.dart';
import '../entities/meal_plan.dart';
import '../entities/meal_plan_draft.dart';
import '../entities/meal_type.dart';
import '../entities/nutrition_history.dart';
import '../entities/nutrition_targets.dart';

abstract interface class DietRepository {
  /// Avisa quando algo da dieta muda (plano, diário, água ou alimentos), para
  /// que as telas que já carregaram os dados (aba Dieta, home) se atualizem.
  Stream<void> get changes;

  /// Metas, consumo, água e refeições de [date] (só a data local importa).
  Future<DailyNutrition> getDailyNutrition(DateTime date);

  /// Consumo por dia de [from] a [to], inclusive (até 92 dias).
  Future<NutritionHistory> getHistory({required DateTime from, required DateTime to});

  /// Plano do usuário logado; `null` enquanto ele não montar a dieta.
  Future<MealPlan?> getMealPlan();

  /// Metas sugeridas pelo perfil; `null` enquanto o cadastro não existir.
  Future<NutritionTargets?> getSuggestedTargets();

  Future<MealPlan> createMealPlan(MealPlanDraft draft);

  /// Substitui nome, metas, refeições e alimentos do plano.
  Future<MealPlan> updateMealPlan(MealPlanDraft draft);

  /// A API inativa o plano; o diário alimentar continua salvo.
  Future<void> deleteMealPlan();

  /// Plano sugerido pela IA (Premium) para as [targets] e [mealTypes]; não é
  /// salvo. Lança `ForbiddenException` para quem não é Premium.
  Future<MealPlan> generateMealPlan({
    required NutritionTargets targets,
    required List<MealType> mealTypes,
    String? preferences,
  });

  /// Catálogo filtrado pelo nome, sem diferenciar acentos; os alimentos do
  /// usuário vêm primeiro. Com [onlyMine], só os dele.
  Future<List<Food>> searchFoods(String query, {bool onlyMine = false});

  Future<Food> createFood(FoodDraft draft);

  Future<Food> updateFood(int id, FoodDraft draft);

  /// A API inativa o alimento; planos e registros que já o usam continuam.
  Future<void> deleteFood(int id);

  /// Produtos industrializados no Open Food Facts (pelo menos 3 letras).
  Future<List<ExternalFood>> searchExternalFoods(String query);

  /// Traz o produto para o catálogo e devolve como alimento.
  Future<Food> importExternalFood(String barcode);

  Future<List<FoodLog>> logFoods({
    required DateTime date,
    required MealType mealType,
    required List<FoodPortion> portions,
  });

  /// Corrige a quantidade ou move o registro para outra refeição.
  Future<FoodLog> updateFoodLog(int id, {required double quantity, required MealType mealType});

  Future<void> deleteFoodLog(int id);

  /// Repete em [to] o que foi registrado em [from] (só [mealType], quando
  /// informado). Devolve os registros criados; vazio quando não havia nada.
  Future<List<FoodLog>> copyFoodLogs({
    required DateTime from,
    required DateTime to,
    MealType? mealType,
  });

  Future<void> logWater({required DateTime date, required int amount});

  Future<void> deleteWaterLog(int id);
}
