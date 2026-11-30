import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/meal_plan_draft.dart';
import 'nutrient_text.dart';

/// Refeição no editor do plano alimentar: horário, alimentos e totais.
class EditorMealCard extends StatelessWidget {
  const EditorMealCard({
    super.key,
    required this.meal,
    required this.onPickTime,
    required this.onAddFood,
    required this.onEditItem,
    required this.onRemoveItem,
    required this.onRemove,
    this.enabled = true,
  });

  final MealDraft meal;
  final VoidCallback onPickTime;
  final VoidCallback onAddFood;
  final ValueChanged<int> onEditItem;
  final ValueChanged<int> onRemoveItem;
  final VoidCallback onRemove;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final time = meal.time;
    final nutrients = meal.nutrients;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meal.mealType.label,
                  style: textTheme.titleSmall?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              ActionChip(
                onPressed: enabled ? onPickTime : null,
                avatar: const Icon(Icons.schedule, size: 16),
                label: Text(time == null ? 'Horário' : Formatters.time(time)),
                backgroundColor: AppColors.surfaceElevated,
                side: BorderSide.none,
                tooltip: 'Alterar horário',
              ),
              IconButton(
                tooltip: 'Remover ${meal.mealType.label.toLowerCase()}',
                onPressed: enabled ? onRemove : null,
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
          if (meal.items.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '${Formatters.calories(nutrients.calories)} · ${NutrientText.macros(nutrients)}',
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 8),
          for (final (index, item) in meal.items.indexed)
            InkWell(
              onTap: enabled ? () => onEditItem(index) : null,
              borderRadius: BorderRadius.circular(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.foodName,
                            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            NutrientText.portion(item.quantity, item.nutrients),
                            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remover ${item.foodName}',
                      onPressed: enabled ? () => onRemoveItem(index) : null,
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          if (meal.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Nenhum alimento ainda.',
                style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: enabled ? onAddFood : null,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Adicionar alimento'),
            ),
          ),
        ],
      ),
    );
  }
}
