import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/session_exercise.dart';

/// Instruções do exercício ("Como fazer"), com GIF quando houver.
Future<void> showExerciseHowToSheet(BuildContext context, SessionExercise exercise) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _HowToContent(exercise: exercise),
  );
}

class _HowToContent extends StatelessWidget {
  const _HowToContent({required this.exercise});

  final SessionExercise exercise;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final details = exercise.exercise;
    final description = details?.description ?? '';
    final gifUrl = details?.gifUrl;
    final muscle = details?.muscleGroup?.label;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('COMO FAZER', style: AppTypography.label),
            const SizedBox(height: 8),
            Text(
              exercise.name,
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (muscle != null) ...[
              const SizedBox(height: 4),
              Text(muscle, style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            ],
            if (gifUrl != null) ...[
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: ColoredBox(
                  color: AppColors.surfaceElevated,
                  child: Image.network(
                    gifUrl,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    semanticLabel: 'Demonstração de ${exercise.name}',
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              description.isEmpty ? 'Ainda não há instruções para este exercício.' : description,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
