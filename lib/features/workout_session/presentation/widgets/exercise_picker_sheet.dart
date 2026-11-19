import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/workout_session_details.dart';
import 'exercise_check.dart';

/// "Trocar exercício": lista os exercícios da sessão e devolve o escolhido.
Future<int?> showExercisePickerSheet(
  BuildContext context, {
  required WorkoutSessionDetails details,
  required int? currentExerciseId,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      final textTheme = Theme.of(context).textTheme;

      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('TROCAR EXERCÍCIO', style: AppTypography.label),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  for (final exercise in details.exercises)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
                      enabled: !exercise.isDone,
                      selected: exercise.id == currentExerciseId,
                      selectedColor: AppColors.textPrimary,
                      leading: ExerciseCheck(
                        isDone: exercise.isDone,
                        isStarted: exercise.isStarted,
                      ),
                      title: Text(
                        exercise.name,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: exercise.isDone ? AppColors.textDisabled : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${exercise.completedSets} de ${exercise.totalSets} séries',
                        style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                      ),
                      trailing: exercise.id == currentExerciseId
                          ? Text(
                              'ATUAL',
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(exercise.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
