import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/ticking_builder.dart';
import '../../../auth/presentation/cubits/session_cubit.dart';
import '../../../workouts/domain/entities/workout.dart';
import '../../domain/entities/home_overview.dart';
import '../cubits/home_cubit.dart';
import '../cubits/home_state.dart';
import '../widgets/home_header.dart';
import '../widgets/home_menu_grid.dart';
import '../widgets/week_progress.dart';
import '../widgets/workout_hero.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _maxContentWidth = 560.0;

  static Future<void> _startWorkout(BuildContext context, Workout workout) async {
    final sessionId = await context.read<HomeCubit>().startWorkout(workout);
    if (sessionId != null && context.mounted) {
      await _openSession(context, sessionId);
    }
  }

  /// Abre o editor de rotina; a home se atualiza pelo aviso de alteração.
  static Future<void> _createRoutine(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    final saved = await context.push<bool>(AppRoutes.newWorkout);

    if (saved ?? false) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Rotina criada. Bora treinar!')));
    }
  }

  /// Abre o treino já na execução e recarrega a home ao voltar.
  static Future<void> _openSession(BuildContext context, int sessionId) async {
    final cubit = context.read<HomeCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final finished = await context.push<bool>(
      AppRoutes.workoutSessionPath(sessionId, openPlayer: true),
    );

    if (finished ?? false) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Treino finalizado. Bom trabalho!')));
    }
    if (!cubit.isClosed) {
      await cubit.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = context.select((SessionCubit cubit) => cubit.state.session?.name);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: MultiBlocListener(
          listeners: [
            BlocListener<HomeCubit, HomeState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status &&
                  current.status == HomeStatus.failure &&
                  current.overview != null,
              listener: (context, state) => _showMessage(context, state.errorMessage!),
            ),
            BlocListener<HomeCubit, HomeState>(
              listenWhen: (previous, current) =>
                  previous.actionError != current.actionError && current.actionError != null,
              listener: (context, state) => _showMessage(context, state.actionError!),
            ),
          ],
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              final overview = state.overview;
              final now = DateTime.now();

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: RefreshIndicator(
                    color: AppColors.textPrimary,
                    backgroundColor: AppColors.surfaceElevated,
                    onRefresh: () => context.read<HomeCubit>().load(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        HomeHeader(
                          name: userName,
                          now: now,
                          onProfilePressed: () => context.go(AppRoutes.profile),
                        ),
                        const SizedBox(height: 32),
                        _Hero(
                          state: state,
                          onStart: (workout) => _startWorkout(context, workout),
                          onResume: (sessionId) => _openSession(context, sessionId),
                          onCreateRoutine: () => _createRoutine(context),
                          onRetry: () => context.read<HomeCubit>().load(),
                        ),
                        if (overview != null && overview.routine.isNotEmpty) ...[
                          const SizedBox(height: 32),
                          WeekProgress(
                            trainedWeekdays: overview.trainedWeekdays,
                            goal: overview.weeklyGoal,
                            today: now,
                          ),
                        ],
                        const SizedBox(height: 28),
                        HomeMenuGrid(
                          items: [
                            HomeMenuItem(
                              icon: Icons.fitness_center,
                              title: 'Treinos',
                              subtitle: _routineSummary(overview),
                              onTap: () => context.go(AppRoutes.workouts),
                            ),
                            HomeMenuItem(
                              icon: Icons.track_changes,
                              title: 'Metas',
                              subtitle: 'Em breve',
                              onTap: () => context.go(AppRoutes.goals),
                            ),
                            HomeMenuItem(
                              icon: Icons.restaurant,
                              title: 'Dieta',
                              subtitle: _dietSummary(overview),
                              onTap: () => context.go(AppRoutes.diet),
                            ),
                            HomeMenuItem(
                              icon: Icons.show_chart,
                              title: 'Evolução',
                              subtitle: 'Em breve',
                              onTap: () => context.go(AppRoutes.goals),
                            ),
                          ],
                        ),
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

  /// `704 / 3.010 kcal hoje`, ou um convite quando não há dados.
  static String _dietSummary(HomeOverview? overview) {
    final nutrition = overview?.nutritionToday;
    if (nutrition == null) {
      return 'Plano e calorias do dia';
    }

    final consumed = Formatters.integer(nutrition.consumed.calories);
    final targets = nutrition.targets;
    return targets == null
        ? '$consumed kcal hoje'
        : '$consumed / ${Formatters.integer(targets.calories.toDouble())} kcal hoje';
  }

  static String _routineSummary(HomeOverview? overview) {
    if (overview == null) {
      return 'Suas rotinas';
    }
    return overview.routine.isEmpty
        ? 'Nenhuma rotina'
        : Formatters.plural(overview.routine.length, 'rotina', 'rotinas');
  }
}

/// Decide o destaque: treino em andamento > treino do dia > criar rotina.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.state,
    required this.onStart,
    required this.onResume,
    required this.onCreateRoutine,
    required this.onRetry,
  });

  final HomeState state;
  final ValueChanged<Workout> onStart;
  final ValueChanged<int> onResume;
  final VoidCallback onCreateRoutine;
  final VoidCallback onRetry;

  /// `Treino A` + quebra de linha + `Peito e tríceps`.
  static String _title(Workout workout) {
    final details = workout.details;
    return details == null ? workout.name : '${workout.name}\n$details';
  }

  static HeroStat _durationStat(Duration duration, String label) {
    return duration.inMinutes < 60
        ? HeroStat(value: '${duration.inMinutes}', unit: 'min', label: label)
        : HeroStat(value: Formatters.duration(duration), label: label);
  }

  @override
  Widget build(BuildContext context) {
    final overview = state.overview;

    if (overview == null) {
      return state.status == HomeStatus.failure
          ? WorkoutHero(
              overline: 'Algo deu errado',
              title: 'Não foi possível carregar seus treinos',
              subtitle: state.errorMessage,
              actionLabel: 'Tentar novamente',
              actionIcon: Icons.refresh,
              onAction: onRetry,
            )
          : const WorkoutHeroSkeleton();
    }

    final active = overview.activeWorkout;
    if (active != null) {
      final session = active.session;

      return TickingBuilder(
        interval: const Duration(seconds: 30),
        builder: (context, now) => WorkoutHero(
          overline: 'Continuar de onde parou',
          title: _title(active.workout),
          stats: [
            _durationStat(now.difference(session.startedAt), 'Decorrido'),
            HeroStat(
              value: '${active.completedExerciseCount}/${session.exerciseCount}',
              label: 'Exercícios',
            ),
            HeroStat(
              value: '${session.loggedSetCount}/${active.workout.setCount}',
              label: 'Séries',
            ),
          ],
          actionLabel: 'Retomar treino',
          actionIcon: Icons.play_arrow_rounded,
          onAction: () => onResume(session.id),
        ),
      );
    }

    final next = overview.nextWorkout;
    if (next != null) {
      return WorkoutHero(
        overline: 'Treino de hoje',
        title: _title(next),
        stats: [
          _durationStat(next.estimatedDuration, 'Duração'),
          HeroStat(value: '${next.exerciseCount}', label: 'Exercícios'),
          HeroStat(value: '${next.setCount}', label: 'Séries'),
        ],
        actionLabel: 'Iniciar treino',
        actionIcon: Icons.play_arrow_rounded,
        isBusy: state.isStartingWorkout,
        onAction: () => onStart(next),
      );
    }

    return WorkoutHero(
      overline: 'Sua rotina',
      title: 'Monte sua primeira rotina',
      subtitle: 'Cadastre seus treinos e o app sugere o treino de cada dia.',
      actionLabel: 'Criar rotina',
      actionIcon: Icons.add,
      onAction: onCreateRoutine,
    );
  }
}
