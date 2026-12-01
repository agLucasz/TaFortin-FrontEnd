import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../domain/entities/daily_nutrition.dart';
import '../../domain/entities/meal_type.dart';
import '../cubits/diet_cubit.dart';
import '../cubits/diet_state.dart';
import '../widgets/daily_meal_section.dart';
import '../widgets/food_quantity_form.dart';
import '../widgets/food_search_sheet.dart';
import '../widgets/meal_type_picker_sheet.dart';
import '../widgets/nutrition_summary.dart';
import '../widgets/water_tracker.dart';

enum _MenuAction { editPlan, deletePlan, copyPreviousDay, history, myFoods }

/// Aba Dieta: metas e consumo do dia, água, refeições do plano e o registro do
/// que foi comido, com navegação pelos dias anteriores.
class DietPage extends StatelessWidget {
  const DietPage({super.key});

  static const _maxContentWidth = 560.0;

  /// Até onde dá para copiar refeições de dias anteriores.
  static const _copyWindow = Duration(days: 365);

  /// Abre o editor do plano e confirma ao voltar. O dia se atualiza sozinho
  /// pelo aviso de alteração do repositório.
  static Future<void> _openEditor(BuildContext context, {required bool hasMealPlan}) async {
    final messenger = ScaffoldMessenger.of(context);

    final saved = await context.push<bool>(AppRoutes.mealPlan);

    if (saved ?? false) {
      _showSnackBar(
        messenger,
        hasMealPlan ? 'Plano alimentar atualizado.' : 'Plano alimentar criado.',
      );
    }
  }

  static Future<void> _confirmDeletePlan(BuildContext context) async {
    final cubit = context.read<DietCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir plano alimentar?'),
        content: const Text(
          'As refeições e metas do plano deixam de aparecer. '
          'Os alimentos que você já registrou continuam salvos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true && await cubit.deleteMealPlan()) {
      _showSnackBar(messenger, 'Plano alimentar excluído.');
    }
  }

  static Future<void> _addFood(BuildContext context, MealType mealType) async {
    final cubit = context.read<DietCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final selection = await showFoodSearchSheet(
      context,
      title: 'Adicionar em ${mealType.label}',
      search: cubit.foodSearch,
    );

    if (selection != null && await cubit.logFood(mealType, selection.food, selection.quantity)) {
      _showSnackBar(messenger, '${selection.food.name} registrado em ${mealType.label}.');
    }
  }

  /// Registra algo em uma refeição que não está no plano nem no dia.
  static Future<void> _addToOtherMeal(BuildContext context, List<MealType> options) async {
    final mealType = await showMealTypePickerSheet(
      context,
      title: 'Qual refeição?',
      options: options,
    );

    if (mealType != null && context.mounted) {
      await _addFood(context, mealType);
    }
  }

  static Future<void> _logPlanned(BuildContext context, DailyMeal meal) async {
    final messenger = ScaffoldMessenger.of(context);

    if (await context.read<DietCubit>().logPlannedMeal(meal)) {
      _showSnackBar(messenger, '${meal.mealType.label} registrado.');
    }
  }

  static Future<void> _editLog(BuildContext context, FoodLog log) async {
    final cubit = context.read<DietCubit>();

    final quantity = await showFoodQuantitySheet(
      context,
      foodName: log.foodName,
      per100g: log.per100g,
      initialQuantity: log.quantity,
    );

    if (quantity != null && quantity != log.quantity) {
      await cubit.updateLog(log, quantity: quantity);
    }
  }

  static Future<void> _moveLog(BuildContext context, FoodLog log) async {
    final cubit = context.read<DietCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final mealType = await showMealTypePickerSheet(
      context,
      title: 'Mover ${log.foodName} para',
      options: [
        for (final mealType in MealType.values)
          if (mealType != log.mealType) mealType,
      ],
    );

    if (mealType != null && await cubit.updateLog(log, mealType: mealType)) {
      _showSnackBar(messenger, '${log.foodName} movido para ${mealType.label}.');
    }
  }

  /// Repete no dia exibido o que foi comido em outro dia (uma refeição, ou o
  /// dia inteiro quando [mealType] é `null`).
  static Future<void> _copyFrom(BuildContext context, DateTime from, {MealType? mealType}) async {
    final cubit = context.read<DietCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final copied = await cubit.copyFrom(from, mealType: mealType);
    if (copied == null) {
      return;
    }

    final what = mealType?.label.toLowerCase() ?? 'refeição';
    _showSnackBar(
      messenger,
      copied == 0
          ? 'Nenhuma $what registrada em ${Formatters.date(from)}.'
          : '${Formatters.plural(copied, 'alimento copiado', 'alimentos copiados')} '
                'de ${Formatters.date(from)}.',
    );
  }

  static Future<void> _pickDayToCopy(BuildContext context, MealType mealType) async {
    final state = context.read<DietCubit>().state;
    final yesterday = state.date.subtract(const Duration(days: 1));

    final from = await showDatePicker(
      context: context,
      helpText: 'Copiar ${mealType.label.toLowerCase()} de',
      initialDate: yesterday,
      firstDate: state.today.subtract(_copyWindow),
      lastDate: state.today,
      selectableDayPredicate: (day) => day != state.date,
    );

    if (from != null && context.mounted) {
      await _copyFrom(context, from, mealType: mealType);
    }
  }

  static Future<void> _onMenu(BuildContext context, _MenuAction action, DietState state) async {
    switch (action) {
      case _MenuAction.editPlan:
        await _openEditor(context, hasMealPlan: state.daily?.hasMealPlan ?? false);
      case _MenuAction.deletePlan:
        await _confirmDeletePlan(context);
      case _MenuAction.copyPreviousDay:
        await _copyFrom(context, state.date.subtract(const Duration(days: 1)));
      case _MenuAction.history:
        await context.push(AppRoutes.nutritionHistory);
      case _MenuAction.myFoods:
        await context.push(AppRoutes.myFoods);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: MultiBlocListener(
          listeners: [
            BlocListener<DietCubit, DietState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status &&
                  current.status == DietStatus.failure &&
                  current.daily != null,
              listener: (context, state) => _showMessage(context, state.errorMessage!),
            ),
            BlocListener<DietCubit, DietState>(
              listenWhen: (previous, current) =>
                  previous.actionError != current.actionError && current.actionError != null,
              listener: (context, state) => _showMessage(context, state.actionError!),
            ),
          ],
          child: BlocBuilder<DietCubit, DietState>(
            builder: (context, state) {
              final cubit = context.read<DietCubit>();
              final daily = state.daily;
              final hasMealPlan = daily?.hasMealPlan ?? false;

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: RefreshIndicator(
                    color: AppColors.textPrimary,
                    backgroundColor: AppColors.surfaceElevated,
                    onRefresh: cubit.load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        _Header(
                          state: state,
                          onCreatePlan: () => _openEditor(context, hasMealPlan: false),
                          onMenu: (action) => _onMenu(context, action, state),
                        ),
                        const SizedBox(height: 16),
                        _DayNavigator(state: state),
                        if (daily == null)
                          _LoadingOrError(state: state)
                        else ...[
                          const SizedBox(height: 24),
                          NutritionSummary(consumed: daily.consumed, targets: daily.targets),
                          const SizedBox(height: 24),
                          _Card(
                            child: WaterTracker(
                              water: daily.water,
                              isSaving: state.isSavingWater,
                              enabled: !state.isBusy,
                              onAdd: cubit.logWater,
                              onUndo: cubit.undoLastWater,
                            ),
                          ),
                          if (!hasMealPlan) ...[
                            const SizedBox(height: 16),
                            _CreatePlanCard(
                              hasTargets: daily.targets != null,
                              onCreate: () => _openEditor(context, hasMealPlan: false),
                            ),
                          ],
                          const SizedBox(height: 32),
                          Row(
                            children: [
                              Expanded(child: Text('REFEIÇÕES', style: AppTypography.label)),
                              if (state.isCopying)
                                const SizedBox.square(
                                  dimension: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final meal in daily.meals) ...[
                            const Divider(),
                            DailyMealSection(
                              meal: meal,
                              isSaving: state.savingMeal == meal.mealType,
                              busyLogId: state.busyLogId,
                              enabled: !state.isBusy,
                              onLogPlanned: () => _logPlanned(context, meal),
                              onAddFood: () => _addFood(context, meal.mealType),
                              onCopyFromDay: () => _pickDayToCopy(context, meal.mealType),
                              onEditLog: (log) => _editLog(context, log),
                              onMoveLog: (log) => _moveLog(context, log),
                              onDeleteLog: cubit.deleteLog,
                            ),
                          ],
                          if (daily.meals.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Text(
                                'Nenhuma refeição registrada neste dia.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            )
                          else
                            const Divider(),
                          if (daily.otherMealTypes.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            OutlinedButton.icon(
                              onPressed: state.isBusy
                                  ? null
                                  : () => _addToOtherMeal(context, daily.otherMealTypes),
                              icon: const Icon(Icons.add, size: 20),
                              label: Text(
                                daily.meals.isEmpty
                                    ? 'Registrar refeição'
                                    : 'Registrar outra refeição',
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static void _showMessage(BuildContext context, String message) {
    _showSnackBar(ScaffoldMessenger.of(context), message);
  }

  static void _showSnackBar(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.onCreatePlan, required this.onMenu});

  final DietState state;
  final VoidCallback onCreatePlan;
  final ValueChanged<_MenuAction> onMenu;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final daily = state.daily;
    final hasMealPlan = daily?.hasMealPlan ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Dieta',
                style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            if (daily != null && !hasMealPlan) ...[
              CircleIconButton(icon: Icons.add, tooltip: 'Montar plano', onPressed: onCreatePlan),
              const SizedBox(width: 8),
            ],
            if (state.isDeletingPlan)
              const SizedBox.square(
                dimension: 42,
                child: Center(
                  child: SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else
              PopupMenuButton<_MenuAction>(
                tooltip: 'Mais opções',
                color: AppColors.surfaceElevated,
                enabled: !state.isBusy,
                onSelected: onMenu,
                itemBuilder: (context) => [
                  if (hasMealPlan)
                    const PopupMenuItem(value: _MenuAction.editPlan, child: Text('Editar plano')),
                  const PopupMenuItem(value: _MenuAction.history, child: Text('Histórico')),
                  const PopupMenuItem(value: _MenuAction.myFoods, child: Text('Meus alimentos')),
                  if (daily != null)
                    const PopupMenuItem(
                      value: _MenuAction.copyPreviousDay,
                      child: Text('Copiar o dia anterior'),
                    ),
                  if (hasMealPlan)
                    PopupMenuItem(
                      value: _MenuAction.deletePlan,
                      child: Text(
                        'Excluir plano',
                        style: textTheme.bodyLarge?.copyWith(color: AppColors.error),
                      ),
                    ),
                ],
                child: const IgnorePointer(
                  child: CircleIconButton(
                    icon: Icons.more_horiz,
                    tooltip: 'Mais opções',
                    onPressed: null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          daily == null
              ? 'Plano alimentar, calorias e proteína do dia'
              : hasMealPlan
              ? 'Siga seu plano e registre o que comer'
              : 'Registre o que comer e acompanhe as calorias',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _DayNavigator extends StatelessWidget {
  const _DayNavigator({required this.state});

  final DietState state;

  String get _label {
    final difference = state.today.difference(state.date).inDays;
    return switch (difference) {
      0 => 'Hoje',
      1 => 'Ontem',
      _ => Formatters.date(state.date),
    };
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DietCubit>();
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Dia anterior',
            onPressed: cubit.previousDay,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: TextButton(
              onPressed: state.isToday ? null : cubit.goToToday,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                disabledForegroundColor: AppColors.textPrimary,
              ),
              child: Text(
                _label,
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Próximo dia',
            onPressed: state.isToday ? null : cubit.nextDay,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _CreatePlanCard extends StatelessWidget {
  const _CreatePlanCard({required this.hasTargets, required this.onCreate});

  /// As metas exibidas vieram do perfil.
  final bool hasTargets;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.restaurant_menu, size: 24, color: AppColors.textPrimary),
          const SizedBox(height: 12),
          Text(
            'Monte seu plano alimentar',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            hasTargets
                ? 'As metas acima foram calculadas pelo seu perfil. Organize as refeições do dia '
                      'para registrar tudo com um toque.'
                : 'Defina metas de calorias e proteína e organize as refeições do dia. '
                      'Complete seu perfil para receber uma sugestão de metas.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 22),
            label: const Text('Criar plano'),
          ),
        ],
      ),
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final DietState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != DietStatus.failure) {
      return const Padding(
        padding: EdgeInsets.only(top: 96),
        child: Center(
          child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          Text(
            'Não foi possível carregar sua dieta',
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
            onPressed: () => context.read<DietCubit>().load(),
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
