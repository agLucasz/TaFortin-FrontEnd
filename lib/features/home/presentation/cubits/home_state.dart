import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/home_overview.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.overview,
    this.errorMessage,
    this.isStartingWorkout = false,
    this.actionError,
  });

  final HomeStatus status;

  /// Mantido durante recarregamentos e falhas para não esvaziar a tela.
  final HomeOverview? overview;

  /// Falha ao carregar o resumo.
  final String? errorMessage;
  final bool isStartingWorkout;

  /// Falha ao iniciar um treino; exibida uma vez.
  final String? actionError;

  bool get isLoading => status == HomeStatus.loading;

  HomeState copyWith({
    HomeStatus? status,
    ValueGetter<HomeOverview?>? overview,
    ValueGetter<String?>? errorMessage,
    bool? isStartingWorkout,
    ValueGetter<String?>? actionError,
  }) {
    return HomeState(
      status: status ?? this.status,
      overview: overview == null ? this.overview : overview(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      isStartingWorkout: isStartingWorkout ?? this.isStartingWorkout,
      actionError: actionError == null ? this.actionError : actionError(),
    );
  }

  @override
  List<Object?> get props => [status, overview, errorMessage, isStartingWorkout, actionError];
}
