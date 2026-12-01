import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/choice_pill.dart';
import '../../domain/entities/meal_type.dart';

/// O que o usuário pediu à IA.
class MealPlanGenerationOptions {
  const MealPlanGenerationOptions({required this.mealTypes, this.preferences});

  final List<MealType> mealTypes;
  final String? preferences;
}

/// Escolha das refeições e das preferências antes de pedir o plano à IA.
/// Devolve `null` se o usuário fechar sem pedir.
Future<MealPlanGenerationOptions?> showGenerateMealPlanSheet(
  BuildContext context, {
  required List<MealType> initialMealTypes,
}) {
  return showModalBottomSheet<MealPlanGenerationOptions>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _GenerateMealPlan(initialMealTypes: initialMealTypes),
  );
}

class _GenerateMealPlan extends StatefulWidget {
  const _GenerateMealPlan({required this.initialMealTypes});

  final List<MealType> initialMealTypes;

  @override
  State<_GenerateMealPlan> createState() => _GenerateMealPlanState();
}

class _GenerateMealPlanState extends State<_GenerateMealPlan> {
  /// Mesmo padrão da API quando nenhuma refeição é escolhida.
  static const _defaultMealTypes = {
    MealType.breakfast,
    MealType.lunch,
    MealType.afternoonSnack,
    MealType.dinner,
  };

  static const _preferencesMaximumLength = 500;

  late final Set<MealType> _mealTypes = widget.initialMealTypes.isEmpty
      ? {..._defaultMealTypes}
      : {...widget.initialMealTypes};
  final _preferencesController = TextEditingController();

  @override
  void dispose() {
    _preferencesController.dispose();
    super.dispose();
  }

  void _toggle(MealType mealType) {
    setState(() {
      if (!_mealTypes.remove(mealType)) {
        _mealTypes.add(mealType);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 20, color: AppColors.textPrimary),
                  const SizedBox(width: 8),
                  Text(
                    'Montar plano com IA',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'A IA monta as refeições com alimentos do catálogo para chegar nas suas metas. '
                'Você revisa tudo antes de salvar.',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              Text('REFEIÇÕES', style: AppTypography.label),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mealType in MealType.values)
                    ChoicePill(
                      label: mealType.label,
                      selected: _mealTypes.contains(mealType),
                      height: 36,
                      onTap: () => _toggle(mealType),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('PREFERÊNCIAS (OPCIONAL)', style: AppTypography.label),
              const SizedBox(height: 10),
              TextField(
                controller: _preferencesController,
                style: AppTypography.input,
                minLines: 2,
                maxLines: 4,
                maxLength: _preferencesMaximumLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ex.: sem lactose, não gosto de peixe, café da manhã rápido',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _mealTypes.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(
                        MealPlanGenerationOptions(
                          mealTypes: [..._mealTypes]..sort((a, b) => a.index.compareTo(b.index)),
                          preferences: _preferencesController.text,
                        ),
                      ),
                icon: const Icon(Icons.auto_awesome, size: 20),
                label: const Text('Gerar plano'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
