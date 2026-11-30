import '../../../../core/utils/formatters.dart';
import '../../domain/entities/nutrients.dart';

/// Textos curtos de nutrientes usados nas listas da dieta.
abstract final class NutrientText {
  /// `P 32 g · C 0 g · G 2,5 g`.
  static String macros(Nutrients nutrients) => [
    'P ${_grams(nutrients.protein)}',
    'C ${_grams(nutrients.carbohydrates)}',
    'G ${_grams(nutrients.fat)}',
  ].join(' · ');

  /// `150 g · 238 kcal`.
  static String portion(double quantity, Nutrients nutrients) =>
      '${Formatters.grams(quantity)} · ${Formatters.calories(nutrients.calories)}';

  // Macros com no máximo uma casa decimal.
  static String _grams(double value) => Formatters.grams((value * 10).round() / 10);
}
