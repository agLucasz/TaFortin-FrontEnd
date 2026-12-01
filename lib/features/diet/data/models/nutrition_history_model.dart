import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/nutrition_history.dart';
import 'nutrients_model.dart';
import 'nutrition_targets_model.dart';

/// `NutritionHistoryDto` de `GET /api/foodlogs/history`.
class NutritionHistoryModel {
  const NutritionHistoryModel({
    required this.from,
    required this.to,
    this.targets,
    required this.days,
    required this.average,
    required this.averageWater,
    required this.loggedDays,
    required this.daysWithinCalorieTarget,
  });

  factory NutritionHistoryModel.fromJson(Map<String, dynamic> json) {
    final targets = json['targets'] as Map<String, dynamic>?;

    return NutritionHistoryModel(
      from: AppDateUtils.parseApiDate(json['from'] as String),
      to: AppDateUtils.parseApiDate(json['to'] as String),
      targets: targets == null ? null : NutritionTargetsModel.fromJson(targets),
      days: [
        for (final item in json['days'] as List? ?? const [])
          NutritionHistoryDayModel.fromJson(item as Map<String, dynamic>),
      ],
      average: NutrientsModel.fromJson(json['average'] as Map<String, dynamic>?),
      averageWater: (json['averageWater'] as num? ?? 0).toInt(),
      loggedDays: json['loggedDays'] as int? ?? 0,
      daysWithinCalorieTarget: json['daysWithinCalorieTarget'] as int? ?? 0,
    );
  }

  final DateTime from;
  final DateTime to;
  final NutritionTargetsModel? targets;
  final List<NutritionHistoryDayModel> days;
  final NutrientsModel average;
  final int averageWater;
  final int loggedDays;
  final int daysWithinCalorieTarget;

  NutritionHistory toEntity() => NutritionHistory(
    from: from,
    to: to,
    targets: targets?.toEntity(),
    days: [for (final day in days) day.toEntity()]..sort((a, b) => a.date.compareTo(b.date)),
    average: average.toEntity(),
    averageWater: averageWater,
    loggedDays: loggedDays,
    daysWithinCalorieTarget: daysWithinCalorieTarget,
  );
}

/// `NutritionHistoryDayDto`; `water` em ml.
class NutritionHistoryDayModel {
  const NutritionHistoryDayModel({
    required this.date,
    required this.consumed,
    required this.water,
    required this.logCount,
  });

  factory NutritionHistoryDayModel.fromJson(Map<String, dynamic> json) {
    return NutritionHistoryDayModel(
      date: AppDateUtils.parseApiDate(json['date'] as String),
      consumed: NutrientsModel.fromJson(json['consumed'] as Map<String, dynamic>?),
      water: (json['water'] as num? ?? 0).toInt(),
      logCount: json['logCount'] as int? ?? 0,
    );
  }

  final DateTime date;
  final NutrientsModel consumed;
  final int water;
  final int logCount;

  NutritionHistoryDay toEntity() => NutritionHistoryDay(
    date: date,
    consumed: consumed.toEntity(),
    water: water,
    logCount: logCount,
  );
}
