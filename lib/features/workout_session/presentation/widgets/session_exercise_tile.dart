import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/session_exercise.dart';
import 'exercise_check.dart';
import 'info_chip.dart';

/// Linha da lista de exercícios na tela de treino atual.
class SessionExerciseTile extends StatelessWidget {
  const SessionExerciseTile({
    super.key,
    required this.exercise,
    required this.weight,
    this.onTap,
    this.onEditWeight,
    this.onHowTo,
  });

  final SessionExercise exercise;

  /// Peso da próxima série (ajustado pelo usuário ou sugerido).
  final double weight;
  final VoidCallback? onTap;
  final VoidCallback? onEditWeight;
  final VoidCallback? onHowTo;

  /// `4 × 10` quando todas as séries têm as mesmas repetições.
  static String setsLabel(SessionExercise exercise) {
    final reps = exercise.plannedSets.map((set) => set.reps).toSet();
    if (reps.length > 1) {
      return Formatters.plural(exercise.totalSets, 'série', 'séries');
    }
    return '${exercise.totalSets} × ${reps.firstOrNull ?? SessionExercise.defaultReps}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muscle = exercise.exercise?.muscleGroup?.label;
    final rest = exercise.restAfter(exercise.nextSetNumber);
    final showProgress = exercise.isStarted && !exercise.isDone;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: ExerciseCheck(isDone: exercise.isDone, isStarted: exercise.isStarted),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          exercise.name,
                          style: textTheme.titleSmall?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (muscle != null) ...[
                        const SizedBox(width: 12),
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            muscle.toUpperCase(),
                            style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      InfoChip(value: setsLabel(exercise)),
                      InfoChip(
                        value: Formatters.weight(weight),
                        unit: 'kg',
                        icon: onEditWeight == null ? null : Icons.edit_outlined,
                        onTap: onEditWeight,
                        semanticLabel: 'Peso: ${Formatters.weight(weight)} kg. Toque para editar.',
                      ),
                      InfoChip(value: Formatters.rest(rest), monospace: true),
                    ],
                  ),
                  if (showProgress) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${exercise.completedSets} de ${exercise.totalSets} séries feitas',
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                  if (onHowTo != null)
                    TextButton(
                      onPressed: onHowTo,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(top: 8, bottom: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.textSecondary,
                        textStyle: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      child: const Text('Como fazer'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
