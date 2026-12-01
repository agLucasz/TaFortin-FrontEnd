import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/usecases/get_nutrition_history_usecase.dart';
import 'nutrition_history_state.dart';

/// Histórico de calorias, macros e água dos últimos 7, 30 ou 90 dias.
class NutritionHistoryCubit extends Cubit<NutritionHistoryState> {
  NutritionHistoryCubit(this._getHistory, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const NutritionHistoryState());

  final GetNutritionHistoryUseCase _getHistory;
  final DateTime Function() _now;

  /// Descarta respostas de um período que o usuário já trocou.
  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;
    final range = state.range;

    emit(state.copyWith(status: NutritionHistoryStatus.loading, errorMessage: () => null));

    try {
      final history = await _getHistory(until: _now(), days: range.days);
      if (requestId == _requestId && !isClosed) {
        emit(state.copyWith(status: NutritionHistoryStatus.success, history: () => history));
      }
    } on Object catch (exception) {
      if (requestId == _requestId && !isClosed) {
        emit(
          state.copyWith(
            status: NutritionHistoryStatus.failure,
            errorMessage: () => exception is AppException
                ? exception.message
                : 'Não foi possível carregar o histórico.',
          ),
        );
      }
    }
  }

  void rangeChanged(HistoryRange range) {
    if (range == state.range) {
      return;
    }

    emit(state.copyWith(range: range, history: () => null));
    load();
  }
}
