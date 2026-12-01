import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../domain/entities/daily_nutrition.dart';

/// Água do dia: total, meta e botões para registrar um copo ou uma garrafa.
class WaterTracker extends StatelessWidget {
  const WaterTracker({
    super.key,
    required this.water,
    required this.onAdd,
    required this.onUndo,
    this.isSaving = false,
    this.enabled = true,
  });

  /// Copo, copo grande e garrafa, em ml.
  static const amounts = [200, 300, 500];

  final DailyWater water;
  final ValueChanged<int> onAdd;
  final VoidCallback onUndo;
  final bool isSaving;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final target = water.target;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('ÁGUA', style: AppTypography.label)),
            if (isSaving)
              const SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2))
            else if (water.lastLog != null)
              TextButton.icon(
                onPressed: enabled ? onUndo : null,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: const Icon(Icons.undo, size: 16),
                label: Text('Desfazer ${_milliliters(water.lastLog!.amount)}'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          label: target == null
              ? 'Água: ${water.consumed} mililitros'
              : 'Água: ${water.consumed} de $target mililitros',
          excludeSemantics: true,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: _milliliters(water.consumed),
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (target != null)
                  TextSpan(
                    text: ' de ${_milliliters(target)}',
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
        ),
        if (target != null && target > 0) ...[
          const SizedBox(height: 10),
          AppProgressBar(value: water.consumed / target, height: 4),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (index, amount) in amounts.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: enabled && !isSaving ? () => onAdd(amount) : null,
                  // Três botões lado a lado cabem até em telas de 320 px.
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: Icon(
                    index == amounts.length - 1 ? Icons.water : Icons.local_drink,
                    size: 18,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('+$amount', maxLines: 1, softWrap: false),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// `750 ml`, `2,8 L`.
  static String _milliliters(int value) =>
      value >= 1000 ? '${Formatters.decimal(value / 1000)} L' : '$value ml';
}
