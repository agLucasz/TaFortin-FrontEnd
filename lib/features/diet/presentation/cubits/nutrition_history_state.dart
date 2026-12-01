import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/nutrition_history.dart';

enum NutritionHistoryStatus { initial, loading, success, failure }

/// Períodos do histórico.
enum HistoryRange {
  week(7, '7 dias'),
  month(30, '30 dias'),
  quarter(90, '90 dias');

  const HistoryRange(this.days, this.label);

  final int days;
  final String label;
}

class NutritionHistoryState extends Equatable {
  const NutritionHistoryState({
    this.status = NutritionHistoryStatus.initial,
    this.range = HistoryRange.week,
    this.history,
    this.errorMessage,
  });

  final NutritionHistoryStatus status;
  final HistoryRange range;

  /// Histórico de [range]; mantido durante recarregamentos do mesmo período.
  final NutritionHistory? history;
  final String? errorMessage;

  bool get isLoading => status == NutritionHistoryStatus.loading;

  NutritionHistoryState copyWith({
    NutritionHistoryStatus? status,
    HistoryRange? range,
    ValueGetter<NutritionHistory?>? history,
    ValueGetter<String?>? errorMessage,
  }) {
    return NutritionHistoryState(
      status: status ?? this.status,
      range: range ?? this.range,
      history: history == null ? this.history : history(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
    );
  }

  @override
  List<Object?> get props => [status, range, history, errorMessage];
}
