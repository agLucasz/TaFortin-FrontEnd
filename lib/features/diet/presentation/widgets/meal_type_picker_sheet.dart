import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/meal_type.dart';

/// Escolha de uma refeição entre [options]. Devolve `null` se o usuário
/// fechar sem escolher.
Future<MealType?> showMealTypePickerSheet(
  BuildContext context, {
  required String title,
  required List<MealType> options,
}) {
  return showModalBottomSheet<MealType>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final textTheme = Theme.of(context).textTheme;

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(title.toUpperCase(), style: AppTypography.label),
            ),
            for (final mealType in options)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(
                  mealType.label,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  Formatters.time(mealType.defaultTime),
                  style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                ),
                onTap: () => Navigator.of(context).pop(mealType),
              ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
