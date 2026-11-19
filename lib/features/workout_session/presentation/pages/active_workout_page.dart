import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/ticking_builder.dart';
import '../../domain/entities/workout_session_details.dart';
import '../cubits/active_workout_cubit.dart';
import '../cubits/active_workout_state.dart';
import '../widgets/exercise_how_to_sheet.dart';
import '../widgets/finish_workout_flow.dart';
import '../widgets/session_exercise_tile.dart';
import '../widgets/weight_editor_sheet.dart';
import 'exercise_player_page.dart';

/// Treino atual: lista de exercícios da sessão, progresso e finalização.
/// A tela de execução é empilhada por cima e compartilha o mesmo cubit.
class ActiveWorkoutPage extends StatefulWidget {
  const ActiveWorkoutPage({super.key, this.openPlayerOnLoad = false});

  /// Abre a execução assim que a sessão carregar (vindo de "Iniciar" ou
  /// "Retomar" na home).
  final bool openPlayerOnLoad;

  @override
  State<ActiveWorkoutPage> createState() => _ActiveWorkoutPageState();
}

class _ActiveWorkoutPageState extends State<ActiveWorkoutPage> {
  static const _maxContentWidth = 560.0;

  bool _playerOpened = false;

  void _openPlayer({int? exerciseId}) {
    final cubit = context.read<ActiveWorkoutCubit>();
    if (exerciseId != null) {
      cubit.selectExercise(exerciseId);
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(value: cubit, child: const ExercisePlayerPage()),
      ),
    );
  }

  void _onLoaded(ActiveWorkoutState state) {
    final details = state.details;
    if (!widget.openPlayerOnLoad || _playerOpened || details == null) {
      return;
    }
    if (state.canEdit && !details.isAllDone) {
      _playerOpened = true;
      _openPlayer();
    }
  }

  /// Fecha a execução (se aberta) e esta tela, avisando a home.
  void _closeAfterFinish() {
    final route = ModalRoute.of(context);
    Navigator.of(context).popUntil((candidate) => candidate == route);
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ActiveWorkoutCubit, ActiveWorkoutState>(
          listenWhen: (previous, current) =>
              previous.status != current.status && current.status == ActiveWorkoutStatus.ready,
          listener: (context, state) => _onLoaded(state),
        ),
        BlocListener<ActiveWorkoutCubit, ActiveWorkoutState>(
          listenWhen: (previous, current) => !previous.isFinished && current.isFinished,
          listener: (context, state) => _closeAfterFinish(),
        ),
        BlocListener<ActiveWorkoutCubit, ActiveWorkoutState>(
          listenWhen: (previous, current) =>
              previous.actionError != current.actionError && current.actionError != null,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.actionError!))),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: BlocBuilder<ActiveWorkoutCubit, ActiveWorkoutState>(
                builder: (context, state) {
                  final details = state.details;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Row(
                          children: [
                            CircleIconButton(
                              icon: Icons.chevron_left,
                              tooltip: 'Voltar',
                              size: 38,
                              onPressed: () => context.pop(),
                            ),
                            const Spacer(),
                            if (details != null && !state.canEdit)
                              Text(
                                'FINALIZADO',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: details == null
                            ? _LoadingOrError(state: state)
                            : _SessionContent(
                                state: state,
                                details: details,
                                onOpenExercise: (id) => _openPlayer(exerciseId: id),
                              ),
                      ),
                      if (details != null && state.canEdit)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                          child: LoadingButton(
                            label: 'Finalizar treino',
                            isLoading: state.isFinishing,
                            onPressed: () => confirmAndFinishWorkout(context),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionContent extends StatelessWidget {
  const _SessionContent({required this.state, required this.details, required this.onOpenExercise});

  final ActiveWorkoutState state;
  final WorkoutSessionDetails details;
  final ValueChanged<int> onOpenExercise;

  String _subtitle(DateTime now) {
    final session = details.session;
    final elapsed = (session.finishedAt ?? now).difference(session.startedAt);

    return [
      if (details.workoutDescription != null) details.workoutDescription!,
      Formatters.plural(details.totalCount, 'exercício', 'exercícios'),
      Formatters.duration(elapsed),
    ].join(' · ');
  }

  Future<void> _editWeight(BuildContext context, int exerciseId) async {
    final cubit = context.read<ActiveWorkoutCubit>();
    final exercise = details.exerciseById(exerciseId)!;

    final weight = await showWeightEditorSheet(
      context,
      exerciseName: exercise.name,
      initialWeight: cubit.state.weightFor(exercise),
    );
    if (weight != null) {
      cubit.setWeight(exerciseId, weight);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = details.totalCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        Text(
          details.workoutName,
          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        TickingBuilder(
          interval: const Duration(seconds: 30),
          builder: (context, now) => Text(
            _subtitle(now),
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: AppProgressBar(value: total == 0 ? 0 : details.completedCount / total)),
            const SizedBox(width: 14),
            Text(
              '${details.completedCount}/$total',
              style: AppTypography.label.copyWith(color: AppColors.textPrimary, letterSpacing: 0.5),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (details.exercises.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              'Esta rotina não tem exercícios.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        for (final exercise in details.exercises) ...[
          const Divider(),
          SessionExerciseTile(
            exercise: exercise,
            weight: state.weightFor(exercise),
            onTap: state.canEdit && !exercise.isDone ? () => onOpenExercise(exercise.id) : null,
            onEditWeight: state.canEdit && !exercise.isDone
                ? () => _editWeight(context, exercise.id)
                : null,
            onHowTo: exercise.exercise?.hasInstructions ?? false
                ? () => showExerciseHowToSheet(context, exercise)
                : null,
          ),
        ],
      ],
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final ActiveWorkoutState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != ActiveWorkoutStatus.failure) {
      return const Center(
        child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Não foi possível abrir o treino',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              state.errorMessage ?? '',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.read<ActiveWorkoutCubit>().retry(),
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
