import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../diet/domain/usecases/watch_diet_changes_usecase.dart';
import '../../../workout_session/domain/usecases/start_workout_session_usecase.dart';
import '../../../workouts/domain/entities/workout.dart';
import '../../../workouts/domain/usecases/watch_workout_changes_usecase.dart';
import '../../domain/usecases/get_home_overview_usecase.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  /// Recarrega quando uma rotina ou a dieta do dia muda (a home fica viva na
  /// navegação por abas e não seria reconstruída).
  HomeCubit(
    this._getOverview,
    this._startSession,
    WatchWorkoutChangesUseCase watchChanges, {
    WatchDietChangesUseCase? watchDietChanges,
  }) : super(const HomeState()) {
    _changesSubscription = watchChanges().listen((_) => load());
    _dietChangesSubscription = watchDietChanges?.call().listen((_) => load());
  }

  final GetHomeOverviewUseCase _getOverview;
  final StartWorkoutSessionUseCase _startSession;
  late final StreamSubscription<void> _changesSubscription;
  late final StreamSubscription<void>? _dietChangesSubscription;

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    await _dietChangesSubscription?.cancel();
    return super.close();
  }

  Future<void> load() async {
    if (state.isLoading) {
      return;
    }

    emit(state.copyWith(status: HomeStatus.loading, errorMessage: () => null));

    try {
      final overview = await _getOverview();
      emit(state.copyWith(status: HomeStatus.success, overview: () => overview));
    } on AppException catch (exception) {
      emit(state.copyWith(status: HomeStatus.failure, errorMessage: () => exception.message));
    } on Object {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: () => 'Não foi possível carregar seus treinos.',
        ),
      );
    }
  }

  /// Começa uma sessão da rotina e devolve o id dela, ou `null` se falhar.
  Future<int?> startWorkout(Workout workout) async {
    if (state.isStartingWorkout) {
      return null;
    }

    emit(state.copyWith(isStartingWorkout: true, actionError: () => null));

    try {
      final session = await _startSession(workout.id);
      emit(state.copyWith(isStartingWorkout: false));
      return session.id;
    } on AppException catch (exception) {
      emit(state.copyWith(isStartingWorkout: false, actionError: () => exception.message));
      return null;
    }
  }
}
