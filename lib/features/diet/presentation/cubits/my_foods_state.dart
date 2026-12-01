import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/food.dart';

enum MyFoodsStatus { initial, loading, success, failure }

class MyFoodsState extends Equatable {
  const MyFoodsState({
    this.status = MyFoodsStatus.initial,
    this.foods,
    this.errorMessage,
    this.deletingId,
    this.actionError,
  });

  final MyFoodsStatus status;

  /// Mantidos durante recarregamentos e falhas para não esvaziar a tela.
  final List<Food>? foods;

  /// Falha ao carregar os alimentos.
  final String? errorMessage;

  /// Alimento sendo excluído.
  final int? deletingId;

  /// Falha ao excluir; exibida uma vez.
  final String? actionError;

  bool get isLoading => status == MyFoodsStatus.loading;

  MyFoodsState copyWith({
    MyFoodsStatus? status,
    ValueGetter<List<Food>?>? foods,
    ValueGetter<String?>? errorMessage,
    ValueGetter<int?>? deletingId,
    ValueGetter<String?>? actionError,
  }) {
    return MyFoodsState(
      status: status ?? this.status,
      foods: foods == null ? this.foods : foods(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      deletingId: deletingId == null ? this.deletingId : deletingId(),
      actionError: actionError == null ? this.actionError : actionError(),
    );
  }

  @override
  List<Object?> get props => [status, foods, errorMessage, deletingId, actionError];
}
