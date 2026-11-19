import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/ticking_builder.dart';
import '../../domain/entities/session_exercise.dart';
import '../../domain/entities/workout_session_details.dart';
import '../cubits/active_workout_cubit.dart';
import '../cubits/active_workout_state.dart';
import '../widgets/exercise_picker_sheet.dart';
import '../widgets/finish_workout_flow.dart';
import '../widgets/rest_timer_panel.dart';
import '../widgets/set_progress_dots.dart';
import '../widgets/square_icon_button.dart';

/// Execução: uma série por vez, com ajuste de peso/repetições e descanso.
class ExercisePlayerPage extends StatelessWidget {
  const ExercisePlayerPage({super.key});

  static const _maxContentWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: BlocBuilder<ActiveWorkoutCubit, ActiveWorkoutState>(
              builder: (context, state) {
                final details = state.details!;
                final exercise = state.currentExercise;

                return LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                          child: exercise == null
                              ? _CompletedView(state: state, details: details)
                              : _SetView(state: state, details: details, exercise: exercise),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.label, required this.startedAt});

  final String label;
  final DateTime startedAt;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Ver treino',
          onPressed: () => Navigator.of(context).pop(),
          visualDensity: VisualDensity.compact,
          style: IconButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(32, 32)),
          icon: const Icon(Icons.chevron_left, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(label, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
        ),
        // Tempo desde o início da sessão.
        TickingBuilder(
          builder: (context, now) => Text(
            Formatters.clock(now.difference(startedAt)),
            style: AppTypography.label.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

enum _Adjusting { weight, reps }

class _SetView extends StatefulWidget {
  const _SetView({required this.state, required this.details, required this.exercise});

  final ActiveWorkoutState state;
  final WorkoutSessionDetails details;
  final SessionExercise exercise;

  @override
  State<_SetView> createState() => _SetViewState();
}

class _SetViewState extends State<_SetView> {
  _Adjusting _adjusting = _Adjusting.weight;

  ActiveWorkoutCubit get _cubit => context.read<ActiveWorkoutCubit>();

  void _step(int direction) {
    switch (_adjusting) {
      case _Adjusting.weight:
        _cubit.adjustWeight(direction * ActiveWorkoutCubit.weightStep);
      case _Adjusting.reps:
        _cubit.adjustReps(direction);
    }
  }

  Future<void> _pickExercise() async {
    final selected = await showExercisePickerSheet(
      context,
      details: widget.details,
      currentExerciseId: widget.exercise.id,
    );
    if (selected != null) {
      _cubit.selectExercise(selected);
    }
  }

  String _previousLabel(int setNumber) {
    final previous = widget.exercise.previousFor(setNumber);
    if (previous == null) {
      return 'Primeira vez neste exercício';
    }
    return 'Anterior: ${Formatters.weight(previous.weight)} kg × ${previous.reps}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = widget.state;
    final exercise = widget.exercise;
    final setNumber = exercise.nextSetNumber;
    final weight = state.weightFor(exercise);
    final reps = state.currentReps;
    final rest = state.rest;

    final canDecrease = switch (_adjusting) {
      _Adjusting.weight => weight > 0,
      _Adjusting.reps => reps > 1,
    };
    final unitLabel = _adjusting == _Adjusting.weight ? 'peso' : 'repetições';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(
          label:
              'EXERCÍCIO ${widget.details.positionOf(exercise.id)} DE ${widget.details.totalCount}',
          startedAt: widget.details.session.startedAt,
        ),
        const SizedBox(height: 12),
        Text(exercise.name, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          _previousLabel(setNumber),
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const Spacer(),
        const SizedBox(height: 32),
        Text(
          'SÉRIE $setNumber DE ${exercise.totalSets}',
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        _AdjustableValue(
          value: Formatters.weight(weight),
          unit: 'kg',
          valueSize: 72,
          unitSize: 20,
          selected: _adjusting == _Adjusting.weight,
          semanticLabel: 'Peso: ${Formatters.weight(weight)} quilos',
          onTap: () => setState(() => _adjusting = _Adjusting.weight),
        ),
        const SizedBox(height: 4),
        _AdjustableValue(
          value: '$reps',
          unit: reps == 1 ? 'repetição' : 'repetições',
          valueSize: 32,
          unitSize: 16,
          selected: _adjusting == _Adjusting.reps,
          semanticLabel: '$reps repetições',
          onTap: () => setState(() => _adjusting = _Adjusting.reps),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SquareIconButton(
              icon: Icons.remove,
              tooltip: 'Diminuir $unitLabel',
              onPressed: canDecrease ? () => _step(-1) : null,
            ),
            const SizedBox(width: 12),
            SquareIconButton(
              icon: Icons.add,
              tooltip: 'Aumentar $unitLabel',
              onPressed: () => _step(1),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SetProgressDots(total: exercise.totalSets, current: setNumber),
        const SizedBox(height: 32),
        const Spacer(),
        RestTimerPanel(rest: rest, plannedRest: exercise.restAfter(setNumber)),
        const SizedBox(height: 20),
        LoadingButton(
          label: 'Concluir série',
          isLoading: state.isSavingSet,
          onPressed: _cubit.completeSet,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: TextButton(onPressed: _cubit.skipExercise, child: const Text('Pular')),
            ),
            Flexible(
              flex: 2,
              child: TextButton(onPressed: _pickExercise, child: const Text('Trocar exercício')),
            ),
            Flexible(
              child: TickingBuilder(
                builder: (context, now) {
                  final canPause = rest != null && !rest.isOver(now);
                  return TextButton(
                    onPressed: canPause ? _cubit.toggleRestPause : null,
                    child: Text(rest?.isPaused ?? false ? 'Retomar' : 'Pausar'),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Valor grande (peso ou repetições). O selecionado recebe os ajustes de
/// `−`/`+` e fica em destaque; o outro fica apagado.
class _AdjustableValue extends StatelessWidget {
  const _AdjustableValue({
    required this.value,
    required this.unit,
    required this.valueSize,
    required this.unitSize,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final String value;
  final String unit;
  final double valueSize;
  final double unitSize;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      hint: 'Toque para ajustar com os botões de menos e mais',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        // Reduz em telas estreitas ou com fonte grande, em vez de estourar.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: textTheme.displayLarge!.copyWith(
                  fontSize: valueSize,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  letterSpacing: -1,
                  color: selected ? AppColors.textPrimary : AppColors.textMuted,
                ),
                child: Text(value),
              ),
              const SizedBox(width: 8),
              Text(
                unit,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: unitSize,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Todas as séries registradas: resumo e finalização.
class _CompletedView extends StatelessWidget {
  const _CompletedView({required this.state, required this.details});

  final ActiveWorkoutState state;
  final WorkoutSessionDetails details;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final setCount = details.exercises.fold(0, (total, item) => total + item.completedSets);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(label: 'TREINO CONCLUÍDO', startedAt: details.session.startedAt),
        const Spacer(),
        const Icon(Icons.check_circle_outline, size: 56, color: AppColors.textPrimary),
        const SizedBox(height: 20),
        Text(
          'Tudo feito!',
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        TickingBuilder(
          interval: const Duration(seconds: 30),
          builder: (context, now) => Text(
            '${Formatters.plural(details.totalCount, 'exercício', 'exercícios')} · '
            '${Formatters.plural(setCount, 'série', 'séries')} · '
            '${Formatters.duration(now.difference(details.session.startedAt))}',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const Spacer(),
        LoadingButton(
          label: 'Finalizar treino',
          isLoading: state.isFinishing,
          onPressed: () => confirmAndFinishWorkout(context),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Ver resumo do treino'),
        ),
      ],
    );
  }
}
