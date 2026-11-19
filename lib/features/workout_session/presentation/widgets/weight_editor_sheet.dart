import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../cubits/active_workout_cubit.dart';
import 'square_icon_button.dart';

/// Ajuste do peso de um exercício a partir da lista do treino atual.
/// Devolve o novo peso, ou `null` se o usuário fechar sem salvar.
Future<double?> showWeightEditorSheet(
  BuildContext context, {
  required String exerciseName,
  required double initialWeight,
}) {
  return showModalBottomSheet<double>(
    context: context,
    showDragHandle: true,
    builder: (context) => _WeightEditor(exerciseName: exerciseName, initialWeight: initialWeight),
  );
}

class _WeightEditor extends StatefulWidget {
  const _WeightEditor({required this.exerciseName, required this.initialWeight});

  final String exerciseName;
  final double initialWeight;

  @override
  State<_WeightEditor> createState() => _WeightEditorState();
}

class _WeightEditorState extends State<_WeightEditor> {
  late double _weight = widget.initialWeight;

  void _adjust(double delta) {
    setState(() {
      _weight = (_weight + delta).clamp(0, ActiveWorkoutCubit.maxWeight).toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('PESO', style: AppTypography.label),
            const SizedBox(height: 6),
            Text(
              widget.exerciseName,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SquareIconButton(
                  icon: Icons.remove,
                  tooltip: 'Diminuir peso',
                  onPressed: _weight <= 0 ? null : () => _adjust(-ActiveWorkoutCubit.weightStep),
                ),
                SizedBox(
                  width: 150,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        Formatters.weight(_weight),
                        style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'kg',
                        style: textTheme.titleMedium?.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                SquareIconButton(
                  icon: Icons.add,
                  tooltip: 'Aumentar peso',
                  onPressed: () => _adjust(ActiveWorkoutCubit.weightStep),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Vale para as próximas séries deste treino.',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_weight),
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
