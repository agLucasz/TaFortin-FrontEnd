import '../entities/daily_nutrition.dart';
import '../entities/food.dart';
import '../entities/meal_plan.dart';
import '../entities/meal_plan_draft.dart';
import '../entities/meal_type.dart';
import '../entities/nutrition_targets.dart';

abstract interface class DietRepository {
  /// Avisa quando o plano alimentar é criado, alterado ou excluído, para que
  /// as telas que já carregaram o dia se atualizem.
  Stream<void> get changes;

  /// Metas, consumo e refeições de [date] (só a data local importa).
  Future<DailyNutrition> getDailyNutrition(DateTime date);

  /// Plano do usuário logado; `null` enquanto ele não montar a dieta.
  Future<MealPlan?> getMealPlan();

  /// Metas sugeridas pelo perfil; `null` enquanto o cadastro não existir.
  Future<NutritionTargets?> getSuggestedTargets();

  Future<MealPlan> createMealPlan(MealPlanDraft draft);

  /// Substitui nome, metas, refeições e alimentos do plano.
  Future<MealPlan> updateMealPlan(MealPlanDraft draft);

  /// A API inativa o plano; o diário alimentar continua salvo.
  Future<void> deleteMealPlan();

  /// Catálogo filtrado pelo nome, sem diferenciar acentos.
  Future<List<Food>> searchFoods(String query);

  Future<List<FoodLog>> logFoods({
    required DateTime date,
    required MealType mealType,
    required List<FoodPortion> portions,
  });

  Future<void> deleteFoodLog(int id);
}
