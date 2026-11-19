import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../domain/entities/workout.dart';
import '../cubits/workouts_cubit.dart';
import '../cubits/workouts_state.dart';
import '../widgets/workout_card.dart';

/// Aba Treinos: rotinas do usuário na ordem em que se revezam, com criação,
/// edição e exclusão.
class WorkoutsPage extends StatelessWidget {
  const WorkoutsPage({super.key});

  static const _maxContentWidth = 560.0;

  /// Abre o editor (nova rotina ou edição) e confirma ao voltar. A lista se
  /// atualiza sozinha pelo aviso de alteração do repositório.
  static Future<void> _openEditor(BuildContext context, {Workout? workout}) async {
    final messenger = ScaffoldMessenger.of(context);

    final saved = await context.push<bool>(
      workout == null ? AppRoutes.newWorkout : AppRoutes.editWorkoutPath(workout.id),
    );

    if (saved ?? false) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(workout == null ? 'Rotina criada.' : 'Rotina atualizada.')),
        );
    }
  }

  static Future<void> _confirmDelete(BuildContext context, Workout workout) async {
    final cubit = context.read<WorkoutsCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir rotina?'),
        content: Text(
          '"${workout.name}" sai da sua lista e do revezamento de treinos. '
          'O histórico dos treinos já feitos continua salvo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    if (await cubit.delete(workout)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Rotina excluída.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: MultiBlocListener(
          listeners: [
            BlocListener<WorkoutsCubit, WorkoutsState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status &&
                  current.status == WorkoutsStatus.failure &&
                  current.workouts != null,
              listener: (context, state) => _showMessage(context, state.errorMessage!),
            ),
            BlocListener<WorkoutsCubit, WorkoutsState>(
              listenWhen: (previous, current) =>
                  previous.actionError != current.actionError && current.actionError != null,
              listener: (context, state) => _showMessage(context, state.actionError!),
            ),
          ],
          child: BlocBuilder<WorkoutsCubit, WorkoutsState>(
            builder: (context, state) {
              final workouts = state.workouts;

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: RefreshIndicator(
                    color: AppColors.textPrimary,
                    backgroundColor: AppColors.surfaceElevated,
                    onRefresh: () => context.read<WorkoutsCubit>().load(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        _Header(workouts: workouts, onCreate: () => _openEditor(context)),
                        if (workouts == null)
                          _LoadingOrError(state: state)
                        else if (workouts.isEmpty)
                          _EmptyState(onCreate: () => _openEditor(context))
                        else ...[
                          const SizedBox(height: 20),
                          for (final (index, workout) in workouts.indexed) ...[
                            const Divider(),
                            WorkoutCard(
                              workout: workout,
                              position: index + 1,
                              isDeleting: state.deletingId == workout.id,
                              onEdit: () => _openEditor(context, workout: workout),
                              onDelete: () => _confirmDelete(context, workout),
                            ),
                          ],
                          const Divider(),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            onPressed: () => _openEditor(context),
                            icon: const Icon(Icons.add, size: 20),
                            label: const Text('Nova rotina'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.workouts, required this.onCreate});

  final List<Workout>? workouts;
  final VoidCallback onCreate;

  String get _subtitle {
    final count = workouts?.length;
    if (count == null) {
      return 'Suas rotinas de treino';
    }
    if (count == 0) {
      return 'Nenhuma rotina ainda';
    }
    return '${Formatters.plural(count, 'rotina', 'rotinas')} · o treino do dia segue esta ordem';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Treinos',
                style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            CircleIconButton(icon: Icons.add, tooltip: 'Nova rotina', onPressed: onCreate),
          ],
        ),
        const SizedBox(height: 4),
        Text(_subtitle, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          const Icon(Icons.fitness_center, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'Monte sua primeira rotina',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Crie treinos como "Treino A · Peito e tríceps", com exercícios, séries e cargas. '
            'O app sugere o treino de cada dia seguindo a ordem das rotinas.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 22),
            label: const Text('Criar rotina'),
          ),
        ],
      ),
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final WorkoutsState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != WorkoutsStatus.failure) {
      return const Padding(
        padding: EdgeInsets.only(top: 96),
        child: Center(
          child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          Text(
            'Não foi possível carregar suas rotinas',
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
            onPressed: () => context.read<WorkoutsCubit>().load(),
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
