import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/workout.dart';

enum WorkoutsStatus { initial, loading, success, failure }

class WorkoutsState extends Equatable {
  const WorkoutsState({
    this.status = WorkoutsStatus.initial,
    this.workouts,
    this.errorMessage,
    this.deletingId,
    this.actionError,
  });

  final WorkoutsStatus status;

  /// Mantidas durante recarregamentos e falhas para não esvaziar a tela.
  final List<Workout>? workouts;

  /// Falha ao carregar as rotinas.
  final String? errorMessage;

  /// Rotina sendo excluída.
  final int? deletingId;

  /// Falha ao excluir; exibida uma vez.
  final String? actionError;

  bool get isLoading => status == WorkoutsStatus.loading;

  WorkoutsState copyWith({
    WorkoutsStatus? status,
    ValueGetter<List<Workout>?>? workouts,
    ValueGetter<String?>? errorMessage,
    ValueGetter<int?>? deletingId,
    ValueGetter<String?>? actionError,
  }) {
    return WorkoutsState(
      status: status ?? this.status,
      workouts: workouts == null ? this.workouts : workouts(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      deletingId: deletingId == null ? this.deletingId : deletingId(),
      actionError: actionError == null ? this.actionError : actionError(),
    );
  }

  @override
  List<Object?> get props => [status, workouts, errorMessage, deletingId, actionError];
}
