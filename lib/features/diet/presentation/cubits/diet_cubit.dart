import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/usecases/delete_food_log_usecase.dart';
import '../../domain/usecases/delete_meal_plan_usecase.dart';
import '../../domain/usecases/get_daily_nutrition_usecase.dart';
import '../../domain/usecases/log_food_usecase.dart';
import '../../domain/usecases/search_foods_usecase.dart';
import '../../domain/usecases/watch_diet_changes_usecase.dart';
import 'diet_state.dart';

/// Aba Dieta: metas e consumo do dia, refeições do plano e o diário
/// alimentar. Recarrega sozinha quando o plano muda em outra tela.
class DietCubit extends Cubit<DietState> {
  DietCubit(
    this._getDailyNutrition,
    this._logFood,
    this._deleteFoodLog,
    this._deleteMealPlan,
    this._searchFoods,
    WatchDietChangesUseCase watchChanges, {
    DateTime Function()? now,
  }) : super(_initialState((now ?? DateTime.now)())) {
    _changesSubscription = watchChanges().listen((_) => load());
  }

  static const _loadErrorMessage = 'Não foi possível carregar sua dieta.';
  static const _actionErrorMessage = 'Ocorreu um erro inesperado. Tente novamente.';

  final GetDailyNutritionUseCase _getDailyNutrition;
  final LogFoodUseCase _logFood;
  final DeleteFoodLogUseCase _deleteFoodLog;
  final DeleteMealPlanUseCase _deleteMealPlan;
  final SearchFoodsUseCase _searchFoods;
  late final StreamSubscription<void> _changesSubscription;

  /// Descarta respostas de um dia que o usuário já deixou para trás.
  int _requestId = 0;

  static DietState _initialState(DateTime now) {
    final today = AppDateUtils.startOfDay(now);
    return DietState(date: today, today: today);
  }

  Future<void> load() async {
    final requestId = ++_requestId;
    final date = state.date;

    emit(state.copyWith(status: DietStatus.loading, errorMessage: () => null));

    try {
      final daily = await _getDailyNutrition(date);
      if (requestId != _requestId || isClosed) {
        return;
      }
      emit(state.copyWith(status: DietStatus.success, daily: () => daily));
    } on Object catch (exception) {
      if (requestId != _requestId || isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: DietStatus.failure,
          errorMessage: () => exception is AppException ? exception.message : _loadErrorMessage,
        ),
      );
    }
  }

  void previousDay() => _goTo(state.date.subtract(const Duration(days: 1)));

  void nextDay() => _goTo(state.date.add(const Duration(days: 1)));

  void goToToday() => _goTo(state.today);

  /// Registra a refeição exatamente como está no plano.
  Future<bool> logPlannedMeal(DailyMeal meal) {
    return _runLog(meal.mealType, meal.plannedPortions);
  }

  Future<bool> logFood(MealType mealType, Food food, double quantity) {
    return _runLog(mealType, [FoodPortion(foodId: food.id, quantity: quantity)]);
  }

  /// Exclui o registro do diário e devolve `true` se deu certo.
  Future<bool> deleteLog(FoodLog log) async {
    if (state.isBusy) {
      return false;
    }

    emit(state.copyWith(deletingLogId: () => log.id, actionError: () => null));

    return _runAction(
      () => _deleteFoodLog(log.id),
      clear: () => state.copyWith(deletingLogId: () => null),
    );
  }

  /// Inativa o plano; a tela recarrega pelo aviso de alteração.
  Future<bool> deleteMealPlan() async {
    if (state.isBusy) {
      return false;
    }

    emit(state.copyWith(isDeletingPlan: true, actionError: () => null));

    return _runAction(
      _deleteMealPlan.call,
      clear: () => state.copyWith(isDeletingPlan: false),
      reload: false,
    );
  }

  /// Busca no catálogo para o seletor de alimentos.
  Future<List<Food>> searchFoods(String query) => _searchFoods(query);

  void _goTo(DateTime date) {
    final day = AppDateUtils.startOfDay(date);
    if (day.isAfter(state.today) || day == state.date) {
      return;
    }

    emit(state.copyWith(date: day, daily: () => null));
    load();
  }

  Future<bool> _runLog(MealType mealType, List<FoodPortion> portions) async {
    if (state.isBusy || portions.isEmpty) {
      return false;
    }

    emit(state.copyWith(savingMeal: () => mealType, actionError: () => null));

    return _runAction(
      () => _logFood(date: state.date, mealType: mealType, portions: portions),
      clear: () => state.copyWith(savingMeal: () => null),
    );
  }

  /// Executa a ação, limpa o indicador de progresso com [clear] e recarrega
  /// o dia para refletir os novos totais.
  Future<bool> _runAction(
    Future<Object?> Function() action, {
    required DietState Function() clear,
    bool reload = true,
  }) async {
    try {
      await action();
      emit(clear());
      if (reload) {
        await load();
      }
      return true;
    } on AppException catch (exception) {
      emit(clear().copyWith(actionError: () => exception.message));
      return false;
    } on Object {
      emit(clear().copyWith(actionError: () => _actionErrorMessage));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    return super.close();
  }
}
