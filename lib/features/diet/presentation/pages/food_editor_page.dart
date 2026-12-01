import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../domain/entities/food_draft.dart';
import '../cubits/food_editor_cubit.dart';
import '../cubits/food_editor_state.dart';

/// Cadastro e edição de um alimento do usuário. Ao salvar, fecha devolvendo o
/// alimento salvo.
class FoodEditorPage extends StatefulWidget {
  const FoodEditorPage({super.key});

  @override
  State<FoodEditorPage> createState() => _FoodEditorPageState();
}

class _FoodEditorPageState extends State<FoodEditorPage> {
  static const _maxContentWidth = 560.0;

  /// Até 999 com uma casa, aceitando vírgula ou ponto.
  static final _decimalPattern = RegExp(r'^\d{0,3}([.,]\d?)?$');

  late final FoodDraft _initial = context.read<FoodEditorCubit>().state.draft;
  late final _nameController = TextEditingController(text: _initial.name);
  late final _caloriesController = TextEditingController(text: _number(_initial.calories));
  late final _proteinController = TextEditingController(text: _number(_initial.protein));
  late final _carbohydratesController = TextEditingController(
    text: _number(_initial.carbohydrates),
  );
  late final _fatController = TextEditingController(text: _number(_initial.fat));

  static String _number(double value) => value == 0 ? '' : Formatters.weight(value);

  static final _decimalFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) => _decimalPattern.hasMatch(newValue.text) ? newValue : oldValue,
  );

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbohydratesController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('O alimento ainda não foi salvo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar editando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    if ((discard ?? false) && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<FoodEditorCubit>().save();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FoodEditorCubit, FoodEditorState>(
      listenWhen: (previous, current) => !previous.isSaved && current.isSaved,
      listener: (context, state) => context.pop(state.savedFood),
      builder: (context, state) {
        final cubit = context.read<FoodEditorCubit>();
        final textTheme = Theme.of(context).textTheme;
        final enabled = !state.isSaving;

        Widget numberField(
          TextEditingController controller,
          String field,
          String label,
          String unit,
        ) {
          return AppTextField(
            controller: controller,
            label: label,
            hintText: '0',
            errorText: state.fieldError(field),
            onChanged: (text) => cubit.nutrientChanged(field, text),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_decimalFormatter],
            textInputAction: TextInputAction.next,
            enabled: enabled,
            suffix: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Align(
                widthFactor: 1,
                child: Text(
                  unit,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
              ),
            ),
          );
        }

        return PopScope(
          canPop: !state.hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _confirmDiscard();
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Row(
                          children: [
                            CircleIconButton(
                              icon: Icons.chevron_left,
                              tooltip: 'Voltar',
                              size: 38,
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          children: [
                            Text(
                              state.isEditing ? 'Editar alimento' : 'Novo alimento',
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Use a tabela nutricional do rótulo, sempre por 100 g.',
                              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 24),
                            AppTextField(
                              controller: _nameController,
                              label: 'Nome',
                              hintText: 'Ex.: Pão de fermentação natural',
                              errorText: state.fieldError(FoodEditorCubit.nameField),
                              onChanged: cubit.nameChanged,
                              textInputAction: TextInputAction.next,
                              enabled: enabled,
                            ),
                            const SizedBox(height: 32),
                            Text('EM 100 G', style: AppTypography.label),
                            const SizedBox(height: 16),
                            numberField(
                              _caloriesController,
                              FoodEditorCubit.caloriesField,
                              'Calorias',
                              'kcal',
                            ),
                            const SizedBox(height: 16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: numberField(
                                    _proteinController,
                                    FoodEditorCubit.proteinField,
                                    'Proteína',
                                    'g',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: numberField(
                                    _carbohydratesController,
                                    FoodEditorCubit.carbohydratesField,
                                    'Carboidr.',
                                    'g',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: numberField(
                                    _fatController,
                                    FoodEditorCubit.fatField,
                                    'Gorduras',
                                    'g',
                                  ),
                                ),
                              ],
                            ),
                            if (state.fieldError(FoodEditorCubit.nutrientsField) case final error?)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  error,
                                  style: textTheme.bodySmall?.copyWith(color: AppColors.error),
                                ),
                              ),
                            const SizedBox(height: 32),
                            Text('MEDIDAS CASEIRAS (OPCIONAL)', style: AppTypography.label),
                            const SizedBox(height: 6),
                            Text(
                              'Para registrar em unidades, como "1 fatia" ou "1 pote".',
                              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 12),
                            for (final (index, serving) in state.draft.servings.indexed)
                              _ServingRow(
                                key: ValueKey(serving.localId),
                                index: index,
                                serving: serving,
                                enabled: enabled,
                              ),
                            if (state.fieldError(FoodEditorCubit.servingsField) case final error?)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  error,
                                  style: textTheme.bodySmall?.copyWith(color: AppColors.error),
                                ),
                              ),
                            if (state.draft.servings.length < FoodDraft.maxServings)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: enabled ? cubit.addServing : null,
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Adicionar medida'),
                                ),
                              ),
                            if (state.saveError != null) ...[
                              const SizedBox(height: 20),
                              FormErrorMessage(state.saveError!),
                            ],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: LoadingButton(
                          label: state.isEditing ? 'Salvar alterações' : 'Cadastrar alimento',
                          isLoading: state.isSaving,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Medida caseira: descrição e quantos gramas ela tem.
class _ServingRow extends StatefulWidget {
  const _ServingRow({super.key, required this.index, required this.serving, required this.enabled});

  final int index;
  final FoodServingDraft serving;
  final bool enabled;

  @override
  State<_ServingRow> createState() => _ServingRowState();
}

class _ServingRowState extends State<_ServingRow> {
  late final _descriptionController = TextEditingController(text: widget.serving.description);
  late final _quantityController = TextEditingController(
    text: widget.serving.quantity == 0 ? '' : Formatters.weight(widget.serving.quantity),
  );

  @override
  void dispose() {
    _descriptionController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FoodEditorCubit>();
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: _descriptionController,
              enabled: widget.enabled,
              style: AppTypography.input,
              maxLength: FoodEditorCubit.servingDescriptionMaximumLength,
              decoration: const InputDecoration(hintText: '1 fatia', counterText: ''),
              onChanged: (text) => cubit.servingChanged(widget.index, description: text),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: _quantityController,
              enabled: widget.enabled,
              style: AppTypography.input,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: InputDecoration(
                hintText: '40',
                suffixText: 'g',
                suffixStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
              onChanged: (text) => cubit.servingChanged(widget.index, quantity: text),
            ),
          ),
          IconButton(
            tooltip: 'Remover medida',
            onPressed: widget.enabled ? () => cubit.removeServing(widget.index) : null,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}
