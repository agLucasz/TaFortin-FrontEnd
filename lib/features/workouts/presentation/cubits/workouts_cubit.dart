import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/workout.dart';
import '../../domain/usecases/delete_workout_usecase.dart';
import '../../domain/usecases/get_workouts_usecase.dart';
import '../../domain/usecases/watch_workout_changes_usecase.dart';
import 'workouts_state.dart';

/// Lista de rotinas da aba Treinos. Recarrega sozinha quando uma rotina é
/// criada, alterada ou excluída em qualquer tela.
class WorkoutsCubit extends Cubit<WorkoutsState> {
  WorkoutsCubit(this._getWorkouts, this._deleteWorkout, WatchWorkoutChangesUseCase watchChanges)
    : super(const WorkoutsState()) {
    _changesSubscription = watchChanges().listen((_) => load());
  }

  final GetWorkoutsUseCase _getWorkouts;
  final DeleteWorkoutUseCase _deleteWorkout;
  late final StreamSubscription<void> _changesSubscription;

  Future<void> load() async {
    if (state.isLoading) {
      return;
    }

    emit(state.copyWith(status: WorkoutsStatus.loading, errorMessage: () => null));

    try {
      final workouts = await _getWorkouts();
      emit(state.copyWith(status: WorkoutsStatus.success, workouts: () => workouts));
    } on AppException catch (exception) {
      emit(state.copyWith(status: WorkoutsStatus.failure, errorMessage: () => exception.message));
    } on Object {
      emit(
        state.copyWith(
          status: WorkoutsStatus.failure,
          errorMessage: () => 'Não foi possível carregar suas rotinas.',
        ),
      );
    }
  }

  /// Exclui a rotina e devolve `true` se deu certo.
  Future<bool> delete(Workout workout) async {
    if (state.deletingId != null) {
      return false;
    }

    emit(state.copyWith(deletingId: () => workout.id, actionError: () => null));

    try {
      await _deleteWorkout(workout.id);
      emit(
        state.copyWith(
          deletingId: () => null,
          workouts: () => state.workouts?.where((item) => item.id != workout.id).toList(),
        ),
      );
      return true;
    } on AppException catch (exception) {
      emit(state.copyWith(deletingId: () => null, actionError: () => exception.message));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    return super.close();
  }
}
