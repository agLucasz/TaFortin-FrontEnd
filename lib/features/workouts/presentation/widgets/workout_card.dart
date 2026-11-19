import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../workout_session/presentation/widgets/info_chip.dart';
import '../../domain/entities/workout.dart';

enum _WorkoutAction { edit, delete }

/// Rotina na lista da aba Treinos.
class WorkoutCard extends StatelessWidget {
  const WorkoutCard({
    super.key,
    required this.workout,
    required this.position,
    required this.onEdit,
    required this.onDelete,
    this.isDeleting = false,
  });

  final Workout workout;

  /// Posição no revezamento (1, 2, 3...).
  final int position;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final details = workout.details;

    return InkWell(
      onTap: isDeleting ? null : onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 36,
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  position.toString().padLeft(2, '0'),
                  style: AppTypography.label.copyWith(letterSpacing: 1),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.name,
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (details != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      details,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      InfoChip(
                        value: Formatters.plural(workout.exerciseCount, 'exercício', 'exercícios'),
                      ),
                      InfoChip(value: Formatters.plural(workout.setCount, 'série', 'séries')),
                      InfoChip(
                        value: '~${Formatters.duration(workout.estimatedDuration)}',
                        monospace: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox.square(
              dimension: 40,
              child: isDeleting
                  ? const Center(
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : PopupMenuButton<_WorkoutAction>(
                      tooltip: 'Opções da rotina',
                      icon: const Icon(Icons.more_vert, size: 20),
                      color: AppColors.surfaceElevated,
                      onSelected: (action) => switch (action) {
                        _WorkoutAction.edit => onEdit(),
                        _WorkoutAction.delete => onDelete(),
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: _WorkoutAction.edit, child: Text('Editar')),
                        PopupMenuItem(
                          value: _WorkoutAction.delete,
                          child: Text(
                            'Excluir',
                            style: textTheme.bodyLarge?.copyWith(color: AppColors.error),
                          ),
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
