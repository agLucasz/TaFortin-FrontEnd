import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/meal_type.dart';

/// Corpo de `POST /api/foodlogs` (`LogFoodConsumptionCommand`).
class LogFoodRequest {
  const LogFoodRequest({required this.date, required this.mealType, required this.portions});

  /// Só a data local é enviada.
  final DateTime date;
  final MealType mealType;
  final List<FoodPortion> portions;

  Map<String, dynamic> toJson() => {
    'date': AppDateUtils.toApiDate(date),
    'mealType': mealType.apiValue,
    'items': [
      for (final portion in portions) {'foodId': portion.foodId, 'quantity': portion.quantity},
    ],
  };
}
