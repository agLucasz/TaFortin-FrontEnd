import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/choice_pill.dart';
import '../../domain/entities/food.dart';
import '../../domain/entities/meal_plan_draft.dart';
import '../../domain/entities/nutrients.dart';
import 'nutrient_text.dart';

/// Ajuste da porção (em gramas) de um alimento, mostrando calorias e macros
/// da porção enquanto o usuário digita.
class FoodQuantityForm extends StatefulWidget {
  const FoodQuantityForm({
    super.key,
    required this.foodName,
    required this.per100g,
    required this.confirmLabel,
    required this.onConfirm,
    this.initialQuantity = MealItemDraft.defaultQuantity,
  });

  final String foodName;
  final Nutrients per100g;
  final String confirmLabel;
  final ValueChanged<double> onConfirm;
  final double initialQuantity;

  @override
  State<FoodQuantityForm> createState() => _FoodQuantityFormState();
}

class _FoodQuantityFormState extends State<FoodQuantityForm> {
  /// Até 9999 com uma casa, aceitando vírgula ou ponto.
  static final _quantityPattern = RegExp(r'^\d{0,4}([.,]\d?)?$');
  static const _shortcuts = [50.0, 100.0, 150.0, 200.0];

  late double _quantity = widget.initialQuantity;
  late final _controller = TextEditingController(text: Formatters.weight(widget.initialQuantity));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isValid => _quantity > 0 && _quantity <= MealItemDraft.maxQuantity;

  void _onTyped(String text) {
    setState(() => _quantity = double.tryParse(text.replaceAll(',', '.')) ?? 0);
  }

  void _setQuantity(double quantity) {
    setState(() => _quantity = quantity);
    _controller.text = Formatters.weight(quantity);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final nutrients = widget.per100g.scale(_quantity / Food.referenceQuantity);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.foodName,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${Formatters.calories(widget.per100g.calories)} a cada 100 g',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: 24),
        Text('QUANTIDADE', style: AppTypography.label),
        const SizedBox(height: 10),
        TextField(
          controller: _controller,
          onChanged: _onTyped,
          autofocus: true,
          style: AppTypography.input,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            TextInputFormatter.withFunction(
              (oldValue, newValue) =>
                  _quantityPattern.hasMatch(newValue.text) ? newValue : oldValue,
            ),
          ],
          decoration: InputDecoration(
            suffixText: 'g',
            suffixStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            errorText: _quantity > MealItemDraft.maxQuantity
                ? 'No máximo ${Formatters.grams(MealItemDraft.maxQuantity)}.'
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (index, shortcut) in _shortcuts.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: ChoicePill(
                  label: Formatters.grams(shortcut),
                  selected: _quantity == shortcut,
                  height: 36,
                  onTap: () => _setQuantity(shortcut),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Text(
                Formatters.calories(_isValid ? nutrients.calories : 0),
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  NutrientText.macros(_isValid ? nutrients : Nutrients.zero),
                  textAlign: TextAlign.end,
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _isValid ? () => widget.onConfirm(_quantity) : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Ajuste da porção de um alimento já escolhido. Devolve `null` se o usuário
/// fechar sem confirmar.
Future<double?> showFoodQuantitySheet(
  BuildContext context, {
  required String foodName,
  required Nutrients per100g,
  required double initialQuantity,
  String confirmLabel = 'Salvar',
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: FoodQuantityForm(
            foodName: foodName,
            per100g: per100g,
            initialQuantity: initialQuantity,
            confirmLabel: confirmLabel,
            onConfirm: (quantity) => Navigator.of(context).pop(quantity),
          ),
        ),
      ),
    ),
  );
}
