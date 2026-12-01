import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/meal_type.dart';

enum DietStatus { initial, loading, success, failure }

class DietState extends Equatable {
  const DietState({
    required this.date,
    required this.today,
    this.status = DietStatus.initial,
    this.daily,
    this.errorMessage,
    this.savingMeal,
    this.busyLogId,
    this.isSavingWater = false,
    this.isCopying = false,
    this.isDeletingPlan = false,
    this.actionError,
  });

  /// Dia exibido (meia-noite local).
  final DateTime date;

  /// Hoje (meia-noite local); não dá para avançar além dele.
  final DateTime today;
  final DietStatus status;

  /// Resumo de [date]. Mantido durante recarregamentos do mesmo dia para não
  /// esvaziar a tela.
  final DailyNutrition? daily;

  /// Falha ao carregar o dia.
  final String? errorMessage;

  /// Refeição recebendo alimentos.
  final MealType? savingMeal;

  /// Registro do diário sendo alterado ou excluído.
  final int? busyLogId;
  final bool isSavingWater;
  final bool isCopying;
  final bool isDeletingPlan;

  /// Falha de uma ação; exibida uma vez.
  final String? actionError;

  bool get isLoading => status == DietStatus.loading;

  bool get isToday => date == today;

  bool get isBusy =>
      savingMeal != null || busyLogId != null || isSavingWater || isCopying || isDeletingPlan;

  DietState copyWith({
    DateTime? date,
    DietStatus? status,
    ValueGetter<DailyNutrition?>? daily,
    ValueGetter<String?>? errorMessage,
    ValueGetter<MealType?>? savingMeal,
    ValueGetter<int?>? busyLogId,
    bool? isSavingWater,
    bool? isCopying,
    bool? isDeletingPlan,
    ValueGetter<String?>? actionError,
  }) {
    return DietState(
      date: date ?? this.date,
      today: today,
      status: status ?? this.status,
      daily: daily == null ? this.daily : daily(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      savingMeal: savingMeal == null ? this.savingMeal : savingMeal(),
      busyLogId: busyLogId == null ? this.busyLogId : busyLogId(),
      isSavingWater: isSavingWater ?? this.isSavingWater,
      isCopying: isCopying ?? this.isCopying,
      isDeletingPlan: isDeletingPlan ?? this.isDeletingPlan,
      actionError: actionError == null ? this.actionError : actionError(),
    );
  }

  @override
  List<Object?> get props => [
    date,
    today,
    status,
    daily,
    errorMessage,
    savingMeal,
    busyLogId,
    isSavingWater,
    isCopying,
    isDeletingPlan,
    actionError,
  ];
}
