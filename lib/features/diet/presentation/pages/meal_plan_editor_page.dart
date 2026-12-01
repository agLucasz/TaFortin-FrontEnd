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
import '../../domain/entities/meal_plan_draft.dart';
import '../../domain/entities/nutrition_targets.dart';
import '../cubits/meal_plan_editor_cubit.dart';
import '../cubits/meal_plan_editor_state.dart';
import '../widgets/editor_meal_card.dart';
import '../widgets/food_quantity_form.dart';
import '../widgets/food_search_sheet.dart';
import '../widgets/generate_meal_plan_sheet.dart';
import '../widgets/meal_type_picker_sheet.dart';
import '../widgets/nutrient_text.dart';

/// Criação e edição do plano alimentar. Ao salvar, fecha devolvendo `true`.
class MealPlanEditorPage extends StatefulWidget {
  const MealPlanEditorPage({super.key});

  @override
  State<MealPlanEditorPage> createState() => _MealPlanEditorPageState();
}

class _MealPlanEditorPageState extends State<MealPlanEditorPage> {
  static const _maxContentWidth = 560.0;

  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbohydratesController = TextEditingController();
  final _fatController = TextEditingController();
  final _waterController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbohydratesController.dispose();
    _fatController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  /// Preenche os campos com o plano carregado (só na abertura).
  void _fillFields(MealPlanEditorState state) {
    _nameController.text = state.draft.name;
    _fillTargets(state.draft.targets);
  }

  void _fillTargets(NutritionTargets targets) {
    _caloriesController.text = '${targets.calories}';
    _proteinController.text = '${targets.protein}';
    _carbohydratesController.text = '${targets.carbohydrates}';
    _fatController.text = '${targets.fat}';
    _waterController.text = targets.water?.toString() ?? '';
  }

  void _applySuggestion(MealPlanEditorState state) {
    final suggested = state.suggestedTargets;
    if (suggested == null) {
      return;
    }

    _fillTargets(suggested);
    context.read<MealPlanEditorCubit>().applySuggestedTargets();
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('As alterações do plano alimentar ainda não foram salvas.'),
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
      // `pop` ignora o `PopScope`, que só barra o "voltar" do sistema.
      Navigator.of(context).pop();
    }
  }

  /// Pede o plano à IA com as metas atuais; o resultado substitui as
  /// refeições do rascunho.
  Future<void> _generate(MealPlanEditorState state) async {
    final cubit = context.read<MealPlanEditorCubit>();
    final messenger = ScaffoldMessenger.of(context);

    if (state.draft.meals.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Substituir as refeições?'),
          content: const Text(
            'A IA vai montar novas refeições no lugar das atuais. Nada é salvo até você '
            'tocar em salvar.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Gerar mesmo assim'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) {
        return;
      }
    }

    final options = await showGenerateMealPlanSheet(
      context,
      initialMealTypes: [for (final meal in state.draft.meals) meal.mealType],
    );
    if (options == null || !mounted) {
      return;
    }

    FocusScope.of(context).unfocus();
    if (await cubit.generate(mealTypes: options.mealTypes, preferences: options.preferences)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Plano sugerido pela IA. Revise as porções e salve.')),
        );
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<MealPlanEditorCubit>().save();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<MealPlanEditorCubit, MealPlanEditorState>(
          listenWhen: (previous, current) =>
              previous.status != current.status && current.status == MealPlanEditorStatus.ready,
          listener: (context, state) => _fillFields(state),
        ),
        BlocListener<MealPlanEditorCubit, MealPlanEditorState>(
          listenWhen: (previous, current) => !previous.isSaved && current.isSaved,
          listener: (context, state) => context.pop(true),
        ),
        BlocListener<MealPlanEditorCubit, MealPlanEditorState>(
          listenWhen: (previous, current) =>
              previous.generateError != current.generateError && current.generateError != null,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.generateError!))),
        ),
      ],
      child: BlocBuilder<MealPlanEditorCubit, MealPlanEditorState>(
        builder: (context, state) {
          final isReady = state.status == MealPlanEditorStatus.ready;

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
                                // `maybePop` respeita o aviso de alterações não salvas.
                                onPressed: () => Navigator.of(context).maybePop(),
                              ),
                              const Spacer(),
                              if (isReady)
                                TextButton.icon(
                                  onPressed: state.isGenerating || state.isSaving
                                      ? null
                                      : () => _generate(state),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.textPrimary,
                                  ),
                                  icon: const Icon(Icons.auto_awesome, size: 18),
                                  label: const Text('Gerar com IA'),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: isReady
                              ? Stack(
                                  children: [
                                    _EditorContent(
                                      state: state,
                                      nameController: _nameController,
                                      caloriesController: _caloriesController,
                                      proteinController: _proteinController,
                                      carbohydratesController: _carbohydratesController,
                                      fatController: _fatController,
                                      waterController: _waterController,
                                      onApplySuggestion: () => _applySuggestion(state),
                                    ),
                                    if (state.isGenerating) const _GeneratingOverlay(),
                                  ],
                                )
                              : _LoadingOrError(state: state),
                        ),
                        if (isReady)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                            child: LoadingButton(
                              label: state.isEditing ? 'Salvar alterações' : 'Criar plano',
                              isLoading: state.isSaving,
                              onPressed: state.isGenerating ? null : _submit,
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
      ),
    );
  }
}

class _EditorContent extends StatelessWidget {
  const _EditorContent({
    required this.state,
    required this.nameController,
    required this.caloriesController,
    required this.proteinController,
    required this.carbohydratesController,
    required this.fatController,
    required this.waterController,
    required this.onApplySuggestion,
  });

  final MealPlanEditorState state;
  final TextEditingController nameController;
  final TextEditingController caloriesController;
  final TextEditingController proteinController;
  final TextEditingController carbohydratesController;
  final TextEditingController fatController;
  final TextEditingController waterController;
  final VoidCallback onApplySuggestion;

  Future<void> _addMeal(BuildContext context) async {
    final cubit = context.read<MealPlanEditorCubit>();

    final mealType = await showMealTypePickerSheet(
      context,
      title: 'Adicionar refeição',
      options: state.draft.availableMealTypes,
    );
    if (mealType != null) {
      cubit.addMeal(mealType);
    }
  }

  Future<void> _addFood(BuildContext context, MealDraft meal) async {
    final cubit = context.read<MealPlanEditorCubit>();

    final selection = await showFoodSearchSheet(
      context,
      title: 'Adicionar em ${meal.mealType.label}',
      search: cubit.foodSearch,
    );
    if (selection != null) {
      cubit.addFood(meal.mealType, selection.food, selection.quantity);
    }
  }

  Future<void> _editItem(BuildContext context, MealDraft meal, int index) async {
    final cubit = context.read<MealPlanEditorCubit>();
    final item = meal.items[index];

    final quantity = await showFoodQuantitySheet(
      context,
      foodName: item.foodName,
      per100g: item.per100g,
      initialQuantity: item.quantity,
    );
    if (quantity != null) {
      cubit.updateItemQuantity(meal.mealType, index, quantity);
    }
  }

  Future<void> _pickTime(BuildContext context, MealDraft meal) async {
    final cubit = context.read<MealPlanEditorCubit>();
    final current = meal.time ?? meal.mealType.defaultTime;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.inHours % 24, minute: current.inMinutes % 60),
    );
    if (picked != null) {
      cubit.setMealTime(meal.mealType, Duration(hours: picked.hour, minutes: picked.minute));
    }
  }

  String get _summary {
    final draft = state.draft;
    if (draft.meals.isEmpty) {
      return 'Defina suas metas e as refeições do dia.';
    }
    return [
      Formatters.plural(draft.meals.length, 'refeição', 'refeições'),
      Formatters.plural(draft.itemCount, 'alimento', 'alimentos'),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MealPlanEditorCubit>();
    final textTheme = Theme.of(context).textTheme;
    final draft = state.draft;
    final enabled = !state.isSaving && !state.isGenerating;

    Widget targetField(
      TextEditingController controller,
      String field,
      String label,
      String unit,
      TextInputAction action,
    ) {
      return AppTextField(
        controller: controller,
        label: label,
        errorText: state.fieldError(field),
        onChanged: (text) => cubit.targetChanged(field, text),
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(5),
        ],
        suffix: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Align(
            widthFactor: 1,
            child: Text(unit, style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted)),
          ),
        ),
        textInputAction: action,
        enabled: enabled,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          state.isEditing ? 'Editar plano alimentar' : 'Novo plano alimentar',
          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(_summary, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: 24),
        AppTextField(
          controller: nameController,
          label: 'Nome',
          hintText: 'Ex.: Dieta de ganho de massa',
          errorText: state.fieldError(MealPlanEditorCubit.nameField),
          onChanged: cubit.nameChanged,
          textInputAction: TextInputAction.next,
          enabled: enabled,
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(child: Text('METAS DIÁRIAS', style: AppTypography.label)),
            if (state.canApplySuggestion)
              TextButton.icon(
                onPressed: enabled ? onApplySuggestion : null,
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: const Text('Usar sugestão do perfil'),
              ),
          ],
        ),
        if (state.suggestedTargets == null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Complete seu perfil para receber uma sugestão de metas.',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: targetField(
                caloriesController,
                MealPlanEditorCubit.caloriesField,
                'Calorias',
                'kcal',
                TextInputAction.next,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: targetField(
                proteinController,
                MealPlanEditorCubit.proteinField,
                'Proteína',
                'g',
                TextInputAction.next,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: targetField(
                carbohydratesController,
                MealPlanEditorCubit.carbohydratesField,
                'Carboidratos',
                'g',
                TextInputAction.next,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: targetField(
                fatController,
                MealPlanEditorCubit.fatField,
                'Gorduras',
                'g',
                TextInputAction.next,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: waterController,
          label: 'Água (opcional)',
          hintText: 'Automática: 35 ml por kg',
          errorText: state.fieldError(MealPlanEditorCubit.waterField),
          onChanged: (text) => cubit.targetChanged(MealPlanEditorCubit.waterField, text),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(5),
          ],
          suffix: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Align(
              widthFactor: 1,
              child: Text('ml', style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted)),
            ),
          ),
          textInputAction: TextInputAction.done,
          enabled: enabled,
        ),
        if (state.saveError != null) ...[
          const SizedBox(height: 20),
          FormErrorMessage(state.saveError!),
        ],
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(child: Text('REFEIÇÕES', style: AppTypography.label)),
            if (draft.meals.isNotEmpty) Text('${draft.meals.length}', style: AppTypography.label),
          ],
        ),
        if (draft.meals.isNotEmpty) ...[const SizedBox(height: 8), _PlannedTotals(draft: draft)],
        const SizedBox(height: 8),
        for (final meal in draft.meals) ...[
          const Divider(),
          EditorMealCard(
            key: ValueKey(meal.mealType),
            meal: meal,
            enabled: enabled,
            onPickTime: () => _pickTime(context, meal),
            onAddFood: () => _addFood(context, meal),
            onEditItem: (index) => _editItem(context, meal, index),
            onRemoveItem: (index) => cubit.removeItem(meal.mealType, index),
            onRemove: () => cubit.removeMeal(meal.mealType),
          ),
        ],
        if (draft.meals.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Nenhuma refeição ainda. Adicione as refeições do seu dia, como café da manhã e almoço.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          )
        else
          const Divider(),
        if (state.mealsError != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              state.mealsError!,
              style: textTheme.bodySmall?.copyWith(color: AppColors.error),
            ),
          ),
        if (draft.availableMealTypes.isNotEmpty) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: enabled ? () => _addMeal(context) : null,
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Adicionar refeição'),
          ),
        ],
      ],
    );
  }
}

/// Total planejado nas refeições comparado com as metas.
class _PlannedTotals extends StatelessWidget {
  const _PlannedTotals({required this.draft});

  final MealPlanDraft draft;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final nutrients = draft.nutrients;
    final targets = draft.targets;

    return Text(
      'Planejado: ${Formatters.integer(nutrients.calories)} de '
      '${Formatters.calories(targets.calories.toDouble())} · ${NutrientText.macros(nutrients)}',
      style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final MealPlanEditorState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != MealPlanEditorStatus.failure) {
      return const Center(
        child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Não foi possível abrir o plano alimentar',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              state.errorMessage ?? '',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.read<MealPlanEditorCubit>().retry(),
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Enquanto a IA monta o plano (pode levar até um minuto).
class _GeneratingOverlay extends StatelessWidget {
  const _GeneratingOverlay();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.background.withValues(alpha: 0.85),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 28,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                const SizedBox(height: 20),
                Text(
                  'A IA está montando seu plano',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Escolhendo alimentos e porções para chegar nas suas metas. '
                  'Isso pode levar até um minuto.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
