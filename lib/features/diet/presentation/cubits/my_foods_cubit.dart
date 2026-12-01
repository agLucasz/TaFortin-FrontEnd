import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/food.dart';
import '../../domain/usecases/delete_food_usecase.dart';
import '../../domain/usecases/get_my_foods_usecase.dart';
import '../../domain/usecases/watch_diet_changes_usecase.dart';
import 'my_foods_state.dart';

/// Alimentos cadastrados pelo usuário. Recarrega quando um deles é criado,
/// alterado ou excluído em qualquer tela.
class MyFoodsCubit extends Cubit<MyFoodsState> {
  MyFoodsCubit(this._getMyFoods, this._deleteFood, WatchDietChangesUseCase watchChanges)
    : super(const MyFoodsState()) {
    _changesSubscription = watchChanges().listen((_) => load());
  }

  final GetMyFoodsUseCase _getMyFoods;
  final DeleteFoodUseCase _deleteFood;
  late final StreamSubscription<void> _changesSubscription;

  Future<void> load() async {
    if (state.isLoading) {
      return;
    }

    emit(state.copyWith(status: MyFoodsStatus.loading, errorMessage: () => null));

    try {
      final foods = await _getMyFoods();
      emit(state.copyWith(status: MyFoodsStatus.success, foods: () => foods));
    } on AppException catch (exception) {
      emit(state.copyWith(status: MyFoodsStatus.failure, errorMessage: () => exception.message));
    } on Object {
      emit(
        state.copyWith(
          status: MyFoodsStatus.failure,
          errorMessage: () => 'Não foi possível carregar seus alimentos.',
        ),
      );
    }
  }

  /// Exclui o alimento e devolve `true` se deu certo.
  Future<bool> delete(Food food) async {
    if (state.deletingId != null) {
      return false;
    }

    emit(state.copyWith(deletingId: () => food.id, actionError: () => null));

    try {
      await _deleteFood(food.id);
      emit(
        state.copyWith(
          deletingId: () => null,
          foods: () => state.foods?.where((item) => item.id != food.id).toList(),
        ),
      );
      return true;
    } on AppException catch (exception) {
      emit(state.copyWith(deletingId: () => null, actionError: () => exception.message));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    return super.close();
  }
}
