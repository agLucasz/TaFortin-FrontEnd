import 'package:equatable/equatable.dart';

import 'meal_plan_draft.dart';
import 'nutrition_targets.dart';

/// O que o editor do plano alimentar precisa para abrir.
class MealPlanEditorData extends Equatable {
  const MealPlanEditorData({required this.draft, required this.isEditing, this.suggestedTargets});

  /// Plano existente convertido para edição, ou um rascunho novo.
  final MealPlanDraft draft;
  final bool isEditing;

  /// Metas calculadas pelo perfil; `null` enquanto o cadastro não existir.
  final NutritionTargets? suggestedTargets;

  @override
  List<Object?> get props => [draft, isEditing, suggestedTargets];
}
