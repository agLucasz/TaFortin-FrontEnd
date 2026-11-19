import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/rest_timer.dart';
import '../../domain/entities/session_exercise.dart';
import '../../domain/entities/workout_session_details.dart';

enum ActiveWorkoutStatus { loading, ready, failure }

class ActiveWorkoutState extends Equatable {
  const ActiveWorkoutState({
    this.status = ActiveWorkoutStatus.loading,
    this.details,
    this.errorMessage,
    this.currentExerciseId,
    this.weightOverrides = const {},
    this.repsDraft,
    this.rest,
    this.isSavingSet = false,
    this.isFinishing = false,
    this.isFinished = false,
    this.actionError,
  });

  final ActiveWorkoutStatus status;
  final WorkoutSessionDetails? details;

  /// Falha ao carregar a sessão.
  final String? errorMessage;

  /// Exercício aberto na tela de execução; `null` quando tudo foi feito.
  final int? currentExerciseId;

  /// Pesos ajustados pelo usuário e ainda não registrados, por exercício.
  final Map<int, double> weightOverrides;

  /// Repetições ajustadas para a série atual.
  final int? repsDraft;
  final RestTimer? rest;
  final bool isSavingSet;
  final bool isFinishing;
  final bool isFinished;

  /// Falha de uma ação (registrar série, finalizar); exibida uma vez.
  final String? actionError;

  bool get canEdit => details?.session.isInProgress ?? false;

  SessionExercise? get currentExercise {
    final id = currentExerciseId;
    return id == null ? null : details?.exerciseById(id);
  }

  double weightFor(SessionExercise exercise) {
    return weightOverrides[exercise.id] ?? exercise.suggestedWeight;
  }

  int get currentReps {
    final exercise = currentExercise;
    return repsDraft ?? exercise?.targetReps(exercise.nextSetNumber) ?? SessionExercise.defaultReps;
  }

  ActiveWorkoutState copyWith({
    ActiveWorkoutStatus? status,
    ValueGetter<WorkoutSessionDetails?>? details,
    ValueGetter<String?>? errorMessage,
    ValueGetter<int?>? currentExerciseId,
    Map<int, double>? weightOverrides,
    ValueGetter<int?>? repsDraft,
    ValueGetter<RestTimer?>? rest,
    bool? isSavingSet,
    bool? isFinishing,
    bool? isFinished,
    ValueGetter<String?>? actionError,
  }) {
    return ActiveWorkoutState(
      status: status ?? this.status,
      details: details == null ? this.details : details(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      currentExerciseId: currentExerciseId == null ? this.currentExerciseId : currentExerciseId(),
      weightOverrides: weightOverrides ?? this.weightOverrides,
      repsDraft: repsDraft == null ? this.repsDraft : repsDraft(),
      rest: rest == null ? this.rest : rest(),
      isSavingSet: isSavingSet ?? this.isSavingSet,
      isFinishing: isFinishing ?? this.isFinishing,
      isFinished: isFinished ?? this.isFinished,
      actionError: actionError == null ? this.actionError : actionError(),
    );
  }

  @override
  List<Object?> get props => [
    status,
    details,
    errorMessage,
    currentExerciseId,
    weightOverrides,
    repsDraft,
    rest,
    isSavingSet,
    isFinishing,
    isFinished,
    actionError,
  ];
}
