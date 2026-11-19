import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/rest_timer.dart';
import '../../domain/usecases/finish_workout_session_usecase.dart';
import '../../domain/usecases/get_workout_session_details_usecase.dart';
import '../../domain/usecases/log_workout_set_usecase.dart';
import 'active_workout_state.dart';

/// Estado compartilhado pelas telas de treino atual e de execução.
class ActiveWorkoutCubit extends Cubit<ActiveWorkoutState> {
  ActiveWorkoutCubit(
    this._getDetails,
    this._logSet,
    this._finishSession, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const ActiveWorkoutState());

  static const weightStep = 2.5;
  static const maxWeight = 999.0;
  static const maxReps = 100;

  static const _loadErrorMessage = 'Não foi possível carregar o treino.';

  final GetWorkoutSessionDetailsUseCase _getDetails;
  final LogWorkoutSetUseCase _logSet;
  final FinishWorkoutSessionUseCase _finishSession;
  final DateTime Function() _clock;

  int? _sessionId;

  Future<void> load(int sessionId) async {
    _sessionId = sessionId;
    emit(state.copyWith(status: ActiveWorkoutStatus.loading, errorMessage: () => null));

    try {
      final details = await _getDetails(sessionId);
      emit(
        state.copyWith(
          status: ActiveWorkoutStatus.ready,
          details: () => details,
          currentExerciseId: () => details.firstPending?.id,
        ),
      );
    } on AppException catch (exception) {
      emit(
        state.copyWith(status: ActiveWorkoutStatus.failure, errorMessage: () => exception.message),
      );
    } on Object {
      emit(
        state.copyWith(status: ActiveWorkoutStatus.failure, errorMessage: () => _loadErrorMessage),
      );
    }
  }

  Future<void> retry() async {
    final sessionId = _sessionId;
    if (sessionId != null) {
      await load(sessionId);
    }
  }

  /// Abre um exercício na tela de execução. Exercícios concluídos são ignorados.
  void selectExercise(int exerciseId) {
    final exercise = state.details?.exerciseById(exerciseId);
    if (exercise == null || exercise.isDone || exerciseId == state.currentExerciseId) {
      return;
    }
    emit(state.copyWith(currentExerciseId: () => exerciseId, repsDraft: () => null));
  }

  void adjustWeight(double delta) {
    final exercise = state.currentExercise;
    if (exercise != null) {
      setWeight(exercise.id, state.weightFor(exercise) + delta);
    }
  }

  void setWeight(int exerciseId, double weight) {
    final value = weight.clamp(0, maxWeight).toDouble();
    emit(state.copyWith(weightOverrides: {...state.weightOverrides, exerciseId: value}));
  }

  void adjustReps(int delta) {
    if (state.currentExercise == null) {
      return;
    }
    final reps = (state.currentReps + delta).clamp(1, maxReps);
    emit(state.copyWith(repsDraft: () => reps));
  }

  /// Registra a série atual, inicia o descanso e avança para a próxima série
  /// ou, se o exercício acabou, para o próximo exercício pendente.
  Future<void> completeSet() async {
    final details = state.details;
    final exercise = state.currentExercise;
    if (details == null || exercise == null || state.isSavingSet || !state.canEdit) {
      return;
    }

    final setNumber = exercise.nextSetNumber;
    final reps = state.currentReps;
    final weight = state.weightFor(exercise);

    emit(state.copyWith(isSavingSet: true, actionError: () => null));

    try {
      final logged = await _logSet(
        sessionId: details.session.id,
        sessionExerciseId: exercise.id,
        setNumber: setNumber,
        reps: reps,
        weight: weight,
      );

      final updatedDetails = state.details!.withLoggedSet(exercise.id, logged);
      final updatedExercise = updatedDetails.exerciseById(exercise.id)!;
      final next = updatedExercise.isDone
          ? updatedDetails.nextPendingAfter(exercise.id)
          : updatedExercise;

      emit(
        state.copyWith(
          details: () => updatedDetails,
          currentExerciseId: () => next?.id,
          repsDraft: () => null,
          // O peso registrado passa a ser a sugestão da próxima série.
          weightOverrides: {...state.weightOverrides}..remove(exercise.id),
          rest: () => next == null
              ? null
              : RestTimer(total: exercise.restAfter(setNumber), startedAt: _clock()),
          isSavingSet: false,
        ),
      );
    } on AppException catch (exception) {
      emit(state.copyWith(isSavingSet: false, actionError: () => exception.message));
    }
  }

  /// Pula para o próximo exercício pendente sem registrar séries.
  void skipExercise() {
    final details = state.details;
    final current = state.currentExercise;
    if (details == null || current == null) {
      return;
    }

    final next = details.nextPendingAfter(current.id);
    if (next == null) {
      _showActionError('Não há outro exercício pendente.');
      return;
    }
    emit(state.copyWith(currentExerciseId: () => next.id, repsDraft: () => null));
  }

  void toggleRestPause() {
    final rest = state.rest;
    if (rest == null) {
      return;
    }
    final now = _clock();
    emit(state.copyWith(rest: () => rest.isPaused ? rest.resume(now) : rest.pause(now)));
  }

  void skipRest() => emit(state.copyWith(rest: () => null));

  Future<void> finish() async {
    final details = state.details;
    if (details == null || state.isFinishing || !state.canEdit) {
      return;
    }

    emit(state.copyWith(isFinishing: true, actionError: () => null));

    try {
      await _finishSession(details.session.id);
      emit(state.copyWith(isFinishing: false, isFinished: true, rest: () => null));
    } on AppException catch (exception) {
      emit(state.copyWith(isFinishing: false, actionError: () => exception.message));
    }
  }

  void _showActionError(String message) {
    // Limpa antes para que a mesma mensagem seja exibida de novo.
    emit(state.copyWith(actionError: () => null));
    emit(state.copyWith(actionError: () => message));
  }
}
