import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/daily_nutrition.dart';
import 'nutrient_text.dart';

/// Uma refeição do dia na aba Dieta: os alimentos registrados e, enquanto
/// nada foi registrado, o que o plano prevê.
class DailyMealSection extends StatelessWidget {
  const DailyMealSection({
    super.key,
    required this.meal,
    required this.onLogPlanned,
    required this.onAddFood,
    required this.onDeleteLog,
    this.isSaving = false,
    this.deletingLogId,
    this.enabled = true,
  });

  final DailyMeal meal;
  final VoidCallback onLogPlanned;
  final VoidCallback onAddFood;
  final ValueChanged<FoodLog> onDeleteLog;
  final bool isSaving;
  final int? deletingLogId;
  final bool enabled;

  String get _caloriesLabel {
    final consumed = Formatters.integer(meal.consumedNutrients.calories);
    if (!meal.isPlanned) {
      return '$consumed kcal';
    }
    return '$consumed / ${Formatters.calories(meal.plannedNutrients.calories)}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final time = meal.time;
    final showPlanned = meal.isPlanned && !meal.isLogged;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                meal.isLogged ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 18,
                color: meal.isLogged ? AppColors.success : AppColors.textDisabled,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  meal.mealType.label,
                  style: textTheme.titleSmall?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              if (time != null) ...[
                Text(Formatters.time(time), style: AppTypography.label.copyWith(letterSpacing: 1)),
                const SizedBox(width: 12),
              ],
              Text(
                _caloriesLabel,
                style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final log in meal.logs)
            _FoodRow(
              name: log.foodName,
              details: NutrientText.portion(log.quantity, log.nutrients),
              trailing: deletingLogId == log.id
                  ? const Padding(
                      padding: EdgeInsets.all(11),
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      tooltip: 'Remover ${log.foodName}',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: enabled ? () => onDeleteLog(log) : null,
                    ),
            ),
          if (showPlanned)
            for (final item in meal.plannedItems)
              _FoodRow(
                name: item.foodName,
                details: '${NutrientText.portion(item.quantity, item.nutrients)} · planejado',
                muted: true,
              ),
          if (!meal.isPlanned && !meal.isLogged)
            Padding(
              padding: const EdgeInsets.only(left: 28, top: 4),
              child: Text(
                'Nada registrado ainda.',
                style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: Wrap(
              spacing: 4,
              children: [
                if (showPlanned)
                  TextButton.icon(
                    onPressed: enabled && !isSaving ? onLogPlanned : null,
                    style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
                    icon: isSaving
                        ? const SizedBox.square(
                            dimension: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.done_all, size: 18),
                    label: const Text('Comi como planejado'),
                  ),
                TextButton.icon(
                  onPressed: enabled && !isSaving ? onAddFood : null,
                  icon: !showPlanned && isSaving
                      ? const SizedBox.square(
                          dimension: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add, size: 18),
                  label: const Text('Adicionar alimento'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  const _FoodRow({required this.name, required this.details, this.trailing, this.muted = false});

  final String name;
  final String details;
  final Widget? trailing;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          const SizedBox(width: 28),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: muted ? AppColors.textSecondary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(details, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
