import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_routes.dart';
import '../../core/widgets/coming_soon_page.dart';
import '../../features/auth/presentation/cubits/login_cubit.dart';
import '../../features/auth/presentation/cubits/register_cubit.dart';
import '../../features/auth/presentation/cubits/session_cubit.dart';
import '../../features/auth/presentation/cubits/session_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/diet/domain/entities/food.dart';
import '../../features/diet/presentation/cubits/diet_cubit.dart';
import '../../features/diet/presentation/cubits/food_editor_cubit.dart';
import '../../features/diet/presentation/cubits/meal_plan_editor_cubit.dart';
import '../../features/diet/presentation/cubits/my_foods_cubit.dart';
import '../../features/diet/presentation/cubits/nutrition_history_cubit.dart';
import '../../features/diet/presentation/pages/diet_page.dart';
import '../../features/diet/presentation/pages/food_editor_page.dart';
import '../../features/diet/presentation/pages/meal_plan_editor_page.dart';
import '../../features/diet/presentation/pages/my_foods_page.dart';
import '../../features/diet/presentation/pages/nutrition_history_page.dart';
import '../../features/home/presentation/cubits/home_cubit.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/profile/presentation/cubits/profile_cubit.dart';
import '../../features/profile/presentation/cubits/profile_editor_cubit.dart';
import '../../features/profile/presentation/pages/profile_editor_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/workout_session/presentation/cubits/active_workout_cubit.dart';
import '../../features/workout_session/presentation/pages/active_workout_page.dart';
import '../../features/workouts/presentation/cubits/workout_editor_cubit.dart';
import '../../features/workouts/presentation/cubits/workouts_cubit.dart';
import '../../features/workouts/presentation/pages/workout_editor_page.dart';
import '../../features/workouts/presentation/pages/workouts_page.dart';
import '../di/injection.dart';
import '../shell/main_shell.dart';

/// Rotas do app. Reavalia o redirecionamento a cada mudança do [SessionCubit],
/// funcionando como o `[Authorize]` dos controllers da API.
class AppRouter {
  AppRouter(this._sessionCubit) : _refresh = _StreamListenable(_sessionCubit.stream);

  final SessionCubit _sessionCubit;
  final _StreamListenable _refresh;

  late final GoRouter config = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _refresh,
    redirect: (context, state) => _redirect(state),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashPage()),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            BlocProvider(create: (_) => sl<LoginCubit>(), child: const LoginPage()),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) =>
            BlocProvider(create: (_) => sl<RegisterCubit>(), child: const RegisterPage()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) =>
                    BlocProvider(create: (_) => sl<HomeCubit>()..load(), child: const HomePage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.workouts,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<WorkoutsCubit>()..load(),
                  child: const WorkoutsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.goals,
                builder: (context, state) => const ComingSoonPage(
                  title: 'Metas',
                  description: 'Defina objetivos e acompanhe sua evolução.',
                  icon: Icons.track_changes,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.diet,
                builder: (context, state) =>
                    BlocProvider(create: (_) => sl<DietCubit>()..load(), child: const DietPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<ProfileCubit>()..load(),
                  child: const ProfilePage(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.workoutSession,
        redirect: (context, state) => _sessionIdFrom(state) == null ? AppRoutes.home : null,
        builder: (context, state) {
          final sessionId = _sessionIdFrom(state)!;

          return BlocProvider(
            key: ValueKey(sessionId),
            create: (_) => sl<ActiveWorkoutCubit>()..load(sessionId),
            child: ActiveWorkoutPage(openPlayerOnLoad: state.uri.queryParameters['play'] == '1'),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.newWorkout,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<WorkoutEditorCubit>()..load(),
          child: const WorkoutEditorPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editWorkout,
        redirect: (context, state) => _idFrom(state) == null ? AppRoutes.workouts : null,
        builder: (context, state) {
          final workoutId = _idFrom(state)!;

          return BlocProvider(
            key: ValueKey(workoutId),
            create: (_) => sl<WorkoutEditorCubit>()..load(workoutId: workoutId),
            child: const WorkoutEditorPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.mealPlan,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<MealPlanEditorCubit>()..load(),
          child: const MealPlanEditorPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.nutritionHistory,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<NutritionHistoryCubit>()..load(),
          child: const NutritionHistoryPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.myFoods,
        builder: (context, state) =>
            BlocProvider(create: (_) => sl<MyFoodsCubit>()..load(), child: const MyFoodsPage()),
      ),
      GoRoute(
        path: AppRoutes.newFood,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<FoodEditorCubit>()..start(),
          child: const FoodEditorPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editFood,
        // A edição recebe o alimento em `extra`; sem ele (link direto), volta à lista.
        redirect: (context, state) => state.extra is Food ? null : AppRoutes.myFoods,
        builder: (context, state) {
          final food = state.extra! as Food;

          return BlocProvider(
            key: ValueKey(food.id),
            create: (_) => sl<FoodEditorCubit>()..start(food: food),
            child: const FoodEditorPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<ProfileEditorCubit>()..load(),
          child: const ProfileEditorPage(),
        ),
      ),
    ],
  );

  static int? _sessionIdFrom(GoRouterState state) => _idFrom(state);

  static int? _idFrom(GoRouterState state) => int.tryParse(state.pathParameters['id'] ?? '');

  static const _fromParameter = 'from';

  String? _redirect(GoRouterState state) {
    final location = state.matchedLocation;
    final isPublicRoute = AppRoutes.publicRoutes.contains(location);
    final isSplash = location == AppRoutes.splash;

    return switch (_sessionCubit.state.status) {
      // Guarda o destino (ex.: um link para o treino) enquanto a sessão é
      // restaurada, para voltar a ele em vez de cair sempre na home.
      SessionStatus.unknown =>
        isSplash
            ? null
            : Uri(
                path: AppRoutes.splash,
                queryParameters: {_fromParameter: state.uri.toString()},
              ).toString(),
      SessionStatus.unauthenticated => isPublicRoute ? null : AppRoutes.login,
      SessionStatus.authenticated =>
        isPublicRoute
            ? AppRoutes.home
            : isSplash
            ? _pendingDestination(state)
            : null,
    };
  }

  static String _pendingDestination(GoRouterState state) {
    final from = state.uri.queryParameters[_fromParameter];
    // Aceita apenas caminhos internos do app.
    final isInternalPath = from != null && from.startsWith('/') && !from.startsWith('//');
    return isInternalPath ? from : AppRoutes.home;
  }

  void dispose() {
    config.dispose();
    _refresh.dispose();
  }
}

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
