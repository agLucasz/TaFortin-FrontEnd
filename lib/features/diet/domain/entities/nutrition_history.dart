import 'package:equatable/equatable.dart';

import 'nutrients.dart';
import 'nutrition_targets.dart';

/// Consumo de um dia no histórico.
class NutritionHistoryDay extends Equatable {
  const NutritionHistoryDay({
    required this.date,
    this.consumed = Nutrients.zero,
    this.water = 0,
    this.logCount = 0,
  });

  /// Só a data (sem horário nem fuso).
  final DateTime date;
  final Nutrients consumed;

  /// Em ml.
  final int water;
  final int logCount;

  bool get isLogged => logCount > 0;

  @override
  List<Object?> get props => [date, consumed, water, logCount];
}

/// Histórico de um período (`GET /api/foodlogs/history`).
class NutritionHistory extends Equatable {
  const NutritionHistory({
    required this.from,
    required this.to,
    this.targets,
    this.days = const [],
    this.average = Nutrients.zero,
    this.averageWater = 0,
    this.loggedDays = 0,
    this.daysWithinCalorieTarget = 0,
  });

  final DateTime from;
  final DateTime to;
  final NutritionTargets? targets;

  /// Todos os dias do período, do mais antigo para o mais recente.
  final List<NutritionHistoryDay> days;

  /// Média dos dias com algum alimento registrado.
  final Nutrients average;
  final int averageWater;
  final int loggedDays;

  /// Dias registrados com calorias a até 10% da meta.
  final int daysWithinCalorieTarget;

  double get maxCalories =>
      days.fold(0, (max, day) => day.consumed.calories > max ? day.consumed.calories : max);

  @override
  List<Object?> get props => [
    from,
    to,
    targets,
    days,
    average,
    averageWater,
    loggedDays,
    daysWithinCalorieTarget,
  ];
}
