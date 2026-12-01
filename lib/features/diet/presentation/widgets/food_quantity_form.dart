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

/// Ajuste da porção de um alimento, em gramas ou em medidas caseiras
/// ("2 × 1 fatia"), mostrando calorias e macros enquanto o usuário digita.
/// Sempre confirma em gramas.
class FoodQuantityForm extends StatefulWidget {
  const FoodQuantityForm({
    super.key,
    required this.foodName,
    required this.per100g,
    required this.confirmLabel,
    required this.onConfirm,
    this.servings = const [],
    this.initialQuantity,
  });

  final String foodName;
  final Nutrients per100g;
  final String confirmLabel;
  final ValueChanged<double> onConfirm;
  final List<FoodServing> servings;

  /// Em gramas. Sem valor, começa em 1 medida caseira (ou 100 g sem medidas).
  final double? initialQuantity;

  @override
  State<FoodQuantityForm> createState() => _FoodQuantityFormState();
}

class _FoodQuantityFormState extends State<FoodQuantityForm> {
  /// Até 9999 com uma casa, aceitando vírgula ou ponto.
  static final _amountPattern = RegExp(r'^\d{0,4}([.,]\d?)?$');
  static const _gramShortcuts = [50.0, 100.0, 150.0, 200.0];
  static const _servingShortcuts = [0.5, 1.0, 2.0, 3.0];

  /// Medida escolhida; `null` em gramas.
  late FoodServing? _serving = widget.initialQuantity == null ? widget.servings.firstOrNull : null;
  late double _amount =
      widget.initialQuantity ?? (_serving == null ? MealItemDraft.defaultQuantity : 1);
  late final _controller = TextEditingController(text: Formatters.weight(_amount));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _quantity => _serving == null ? _amount : _amount * _serving!.quantity;

  bool get _isValid => _quantity > 0 && _quantity <= MealItemDraft.maxQuantity;

  void _onTyped(String text) {
    setState(() => _amount = double.tryParse(text.replaceAll(',', '.')) ?? 0);
  }

  void _setAmount(double amount) {
    setState(() => _amount = amount);
    _controller.text = Formatters.weight(amount);
  }

  /// Troca a unidade mantendo a mesma porção, quando possível.
  void _selectUnit(FoodServing? serving) {
    if (serving == _serving) {
      return;
    }

    final grams = _quantity;
    setState(() => _serving = serving);
    _setAmount(
      serving == null ? (grams > 0 ? grams.roundToDouble() : MealItemDraft.defaultQuantity) : 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final nutrients = widget.per100g.scale(_quantity / Food.referenceQuantity);
    final serving = _serving;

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
        if (widget.servings.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('MEDIDA', style: AppTypography.label),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final item in widget.servings) ...[
                  ChoicePill(
                    label: '${item.description} (${Formatters.grams(item.quantity)})',
                    selected: serving == item,
                    onTap: () => _selectUnit(item),
                  ),
                  const SizedBox(width: 8),
                ],
                ChoicePill(
                  label: 'Gramas',
                  selected: serving == null,
                  onTap: () => _selectUnit(null),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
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
              (oldValue, newValue) => _amountPattern.hasMatch(newValue.text) ? newValue : oldValue,
            ),
          ],
          decoration: InputDecoration(
            suffixText: serving == null ? 'g' : '× ${serving.description}',
            suffixStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            helperText: serving == null || !_isValid ? null : '= ${Formatters.grams(_quantity)}',
            errorText: _quantity > MealItemDraft.maxQuantity
                ? 'No máximo ${Formatters.grams(MealItemDraft.maxQuantity)}.'
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (index, shortcut)
                in (serving == null ? _gramShortcuts : _servingShortcuts).indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: ChoicePill(
                  label: serving == null
                      ? Formatters.grams(shortcut)
                      : '${Formatters.weight(shortcut)}×',
                  selected: _amount == shortcut,
                  height: 36,
                  onTap: () => _setAmount(shortcut),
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

/// Ajuste da porção de um alimento já escolhido. Devolve a quantidade em
/// gramas, ou `null` se o usuário fechar sem confirmar.
Future<double?> showFoodQuantitySheet(
  BuildContext context, {
  required String foodName,
  required Nutrients per100g,
  required double initialQuantity,
  List<FoodServing> servings = const [],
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
            servings: servings,
            initialQuantity: initialQuantity,
            confirmLabel: confirmLabel,
            onConfirm: (quantity) => Navigator.of(context).pop(quantity),
          ),
        ),
      ),
    ),
  );
}
