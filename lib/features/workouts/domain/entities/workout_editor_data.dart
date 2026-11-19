import 'package:equatable/equatable.dart';

import '../../../exercises/domain/entities/exercise.dart';
import 'workout_draft.dart';

/// O que o editor de rotina precisa para abrir.
class WorkoutEditorData extends Equatable {
  const WorkoutEditorData({required this.catalog, required this.draft});

  /// Catálogo de exercícios em ordem alfabética.
  final List<Exercise> catalog;

  /// Rotina existente convertida para edição, ou um rascunho vazio.
  final WorkoutDraft draft;

  @override
  List<Object?> get props => [catalog, draft];
}
