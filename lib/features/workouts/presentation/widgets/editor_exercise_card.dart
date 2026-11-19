import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/workout_draft.dart';

enum _ExerciseAction { moveUp, moveDown, remove }

/// Exercício no editor de rotina: nome, grupo muscular e a tabela de séries.
/// Deve ficar dentro de uma `ReorderableListView` (alça de arrastar).
class EditorExerciseCard extends StatelessWidget {
  const EditorExerciseCard({
    super.key,
    required this.exercise,
    required this.index,
    required this.onEditSet,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onRemove,
    this.onMoveUp,
    this.onMoveDown,
    this.enabled = true,
  });

  final WorkoutExerciseDraft exercise;

  /// Posição na lista (base 0), usada pela alça de arrastar.
  final int index;
  final ValueChanged<int> onEditSet;
  final VoidCallback onAddSet;
  final ValueChanged<int> onRemoveSet;
  final VoidCallback onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final bool enabled;

  /// Recuo da tabela de séries, alinhando-a com o nome do exercício.
  static const _contentIndent = 32.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muscle = exercise.exercise?.muscleGroup?.label;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                enabled: enabled,
                child: const Tooltip(
                  message: 'Arrastar para reordenar',
                  child: SizedBox(
                    width: _contentIndent,
                    height: 40,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(Icons.drag_indicator, size: 20, color: AppColors.textMuted),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (muscle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        muscle.toUpperCase(),
                        style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<_ExerciseAction>(
                tooltip: 'Opções do exercício',
                enabled: enabled,
                icon: const Icon(Icons.more_vert, size: 20),
                color: AppColors.surfaceElevated,
                onSelected: (action) => switch (action) {
                  _ExerciseAction.moveUp => onMoveUp?.call(),
                  _ExerciseAction.moveDown => onMoveDown?.call(),
                  _ExerciseAction.remove => onRemove(),
                },
                itemBuilder: (context) => [
                  if (onMoveUp != null)
                    const PopupMenuItem(
                      value: _ExerciseAction.moveUp,
                      child: Text('Mover para cima'),
                    ),
                  if (onMoveDown != null)
                    const PopupMenuItem(
                      value: _ExerciseAction.moveDown,
                      child: Text('Mover para baixo'),
                    ),
                  PopupMenuItem(
                    value: _ExerciseAction.remove,
                    child: Text(
                      'Remover exercício',
                      style: textTheme.bodyLarge?.copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: _contentIndent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SetRowLayout(
                  number: Text('SÉRIE'),
                  reps: Text('REPS'),
                  weight: Text('PESO'),
                  rest: Text('DESCANSO'),
                ),
                for (final (setIndex, set) in exercise.sets.indexed)
                  _SetRow(
                    number: setIndex + 1,
                    set: set,
                    onTap: enabled ? () => onEditSet(setIndex) : null,
                    onRemove: enabled && exercise.sets.length > 1
                        ? () => onRemoveSet(setIndex)
                        : null,
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: enabled ? onAddSet : null,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Adicionar série'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Colunas da tabela de séries, compartilhadas pelo cabeçalho e pelas linhas.
/// Os textos herdam a fonte mono de legenda.
class _SetRowLayout extends StatelessWidget {
  const _SetRowLayout({
    required this.number,
    required this.reps,
    required this.weight,
    required this.rest,
    this.trailing,
  });

  final Widget number;
  final Widget reps;
  final Widget weight;
  final Widget rest;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: AppTypography.caption.copyWith(color: AppColors.textMuted),
      child: Row(
        children: [
          SizedBox(width: 48, child: number),
          Expanded(child: reps),
          Expanded(flex: 2, child: weight),
          Expanded(flex: 2, child: rest),
          SizedBox(width: 40, child: trailing),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.number, required this.set, this.onTap, this.onRemove});

  final int number;
  final WorkoutSetDraft set;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    );
    final weight = Formatters.weight(set.targetWeight);
    final rest = Formatters.rest(set.restDuration);

    return Semantics(
      button: onTap != null,
      label:
          'Série $number: ${set.reps} repetições, $weight kg, descanso de $rest. '
          'Toque para editar.',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _SetRowLayout(
            number: Text('$number'),
            reps: Text('${set.reps}', style: valueStyle),
            weight: Text.rich(
              TextSpan(
                text: weight,
                style: valueStyle,
                children: [
                  TextSpan(
                    text: ' kg',
                    style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            rest: Text(rest, style: AppTypography.caption.copyWith(fontSize: 11)),
            trailing: IconButton(
              tooltip: 'Remover série $number',
              onPressed: onRemove,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close,
                size: 16,
                color: onRemove == null ? AppColors.textDisabled : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
