import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/usecases/diet_diary_usecases.dart';
import '../../domain/usecases/food_search_usecases.dart';
import '../../domain/usecases/get_daily_nutrition_usecase.dart';
import '../../domain/usecases/watch_diet_changes_usecase.dart';
import 'diet_state.dart';

/// Aba Dieta: metas e consumo do dia, água, refeições do plano e o diário
/// alimentar. Recarrega sempre que a dieta muda (aqui ou em outra tela), pelo
/// aviso do repositório.
class DietCubit extends Cubit<DietState> {
  DietCubit(
    this._getDailyNutrition,
    this._actions,
    this.foodSearch,
    WatchDietChangesUseCase watchChanges, {
    DateTime Function()? now,
  }) : super(_initialState((now ?? DateTime.now)())) {
    _changesSubscription = watchChanges().listen((_) => load());
  }

  static const _loadErrorMessage = 'Não foi possível carregar sua dieta.';
  static const _actionErrorMessage = 'Ocorreu um erro inesperado. Tente novamente.';

  final GetDailyNutritionUseCase _getDailyNutrition;
  final DietDiaryUseCases _actions;

  /// Catálogo e Open Food Facts, para o seletor de alimentos.
  final FoodSearchUseCases foodSearch;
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
    return _logPortions(meal.mealType, meal.plannedPortions);
  }

  Future<bool> logFood(MealType mealType, Food food, double quantity) {
    return _logPortions(mealType, [FoodPortion(foodId: food.id, quantity: quantity)]);
  }

  /// Corrige a quantidade ou move o registro para outra refeição.
  Future<bool> updateLog(FoodLog log, {double? quantity, MealType? mealType}) {
    return _run(
      () => _actions.updateFoodLog(log, quantity: quantity, mealType: mealType),
      busy: (state) => state.copyWith(busyLogId: () => log.id),
      idle: (state) => state.copyWith(busyLogId: () => null),
    );
  }

  Future<bool> deleteLog(FoodLog log) {
    return _run(
      () => _actions.deleteFoodLog(log.id),
      busy: (state) => state.copyWith(busyLogId: () => log.id),
      idle: (state) => state.copyWith(busyLogId: () => null),
    );
  }

  /// Repete no dia exibido o que foi comido em [from] (só [mealType], quando
  /// informado). Devolve quantos alimentos foram copiados, ou `null` se falhar.
  Future<int?> copyFrom(DateTime from, {MealType? mealType}) async {
    if (state.isBusy) {
      return null;
    }

    emit(state.copyWith(isCopying: true, actionError: () => null));

    try {
      final copied = await _actions.copyFoodLogs(
        from: AppDateUtils.startOfDay(from),
        to: state.date,
        mealType: mealType,
      );
      emit(state.copyWith(isCopying: false));
      return copied.length;
    } on Object catch (exception) {
      _emitActionError((state) => state.copyWith(isCopying: false), exception);
      return null;
    }
  }

  /// [amount] em ml.
  Future<bool> logWater(int amount) {
    return _run(
      () => _actions.logWater(date: state.date, amount: amount),
      busy: (state) => state.copyWith(isSavingWater: true),
      idle: (state) => state.copyWith(isSavingWater: false),
    );
  }

  /// Desfaz o último copo registrado no dia.
  Future<bool> undoLastWater() async {
    final last = state.daily?.water.lastLog;
    if (last == null) {
      return false;
    }

    return _run(
      () => _actions.deleteWaterLog(last.id),
      busy: (state) => state.copyWith(isSavingWater: true),
      idle: (state) => state.copyWith(isSavingWater: false),
    );
  }

  /// Inativa o plano; o diário continua salvo.
  Future<bool> deleteMealPlan() {
    return _run(
      _actions.deleteMealPlan.call,
      busy: (state) => state.copyWith(isDeletingPlan: true),
      idle: (state) => state.copyWith(isDeletingPlan: false),
    );
  }

  void _goTo(DateTime date) {
    final day = AppDateUtils.startOfDay(date);
    if (day.isAfter(state.today) || day == state.date) {
      return;
    }

    emit(state.copyWith(date: day, daily: () => null));
    load();
  }

  Future<bool> _logPortions(MealType mealType, List<FoodPortion> portions) {
    if (portions.isEmpty) {
      return Future.value(false);
    }

    return _run(
      () => _actions.logFood(date: state.date, mealType: mealType, portions: portions),
      busy: (state) => state.copyWith(savingMeal: () => mealType),
      idle: (state) => state.copyWith(savingMeal: () => null),
    );
  }

  /// Executa a ação mostrando o progresso com [busy] e devolve `true` se deu
  /// certo. O dia recarrega pelo aviso de alteração do repositório.
  Future<bool> _run(
    Future<Object?> Function() action, {
    required DietState Function(DietState state) busy,
    required DietState Function(DietState state) idle,
  }) async {
    if (state.isBusy) {
      return false;
    }

    emit(busy(state.copyWith(actionError: () => null)));

    try {
      await action();
      emit(idle(state));
      return true;
    } on Object catch (exception) {
      _emitActionError(idle, exception);
      return false;
    }
  }

  void _emitActionError(DietState Function(DietState state) idle, Object exception) {
    emit(
      idle(state).copyWith(
        actionError: () => exception is AppException ? exception.message : _actionErrorMessage,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    return super.close();
  }
}
