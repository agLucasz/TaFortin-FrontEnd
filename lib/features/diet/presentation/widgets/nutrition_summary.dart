import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../domain/entities/nutrients.dart';
import '../../domain/entities/nutrition_targets.dart';

/// Calorias e macronutrientes consumidos no dia, comparados com as metas.
class NutritionSummary extends StatelessWidget {
  const NutritionSummary({super.key, required this.consumed, this.targets});

  final Nutrients consumed;

  /// Sem metas, mostra só o consumido.
  final NutritionTargets? targets;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final targets = this.targets;
    final remaining = targets == null ? null : targets.calories - consumed.calories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('CALORIAS', style: AppTypography.label),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Formatters.integer(consumed.calories),
              style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, height: 1),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  targets == null
                      ? 'kcal'
                      : 'de ${Formatters.calories(targets.calories.toDouble())}',
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),
            if (remaining != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  remaining >= 0
                      ? 'Restam ${Formatters.integer(remaining)}'
                      : 'Passou ${Formatters.integer(-remaining)}',
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: remaining >= 0 ? AppColors.textSecondary : AppColors.warning,
                  ),
                ),
              ),
          ],
        ),
        if (targets != null) ...[
          const SizedBox(height: 14),
          AppProgressBar(value: _progress(consumed.calories, targets.calories), height: 6),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _MacroColumn(
                label: 'Proteína',
                consumed: consumed.protein,
                target: targets?.protein,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _MacroColumn(
                label: 'Carboidratos',
                consumed: consumed.carbohydrates,
                target: targets?.carbohydrates,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _MacroColumn(label: 'Gorduras', consumed: consumed.fat, target: targets?.fat),
            ),
          ],
        ),
      ],
    );
  }

  static double _progress(double consumed, int target) => target <= 0 ? 0 : consumed / target;
}

class _MacroColumn extends StatelessWidget {
  const _MacroColumn({required this.label, required this.consumed, this.target});

  final String label;
  final double consumed;
  final int? target;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final target = this.target;

    return Semantics(
      label: target == null
          ? '$label: ${Formatters.integer(consumed)} gramas'
          : '$label: ${Formatters.integer(consumed)} de $target gramas',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: Formatters.integer(consumed),
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: target == null ? ' g' : ' / $target g',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (target != null) ...[
            const SizedBox(height: 8),
            AppProgressBar(value: NutritionSummary._progress(consumed, target), height: 3),
          ],
        ],
      ),
    );
  }
}
