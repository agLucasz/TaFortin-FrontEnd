import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/choice_pill.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../domain/entities/nutrition_history.dart';
import '../cubits/nutrition_history_cubit.dart';
import '../cubits/nutrition_history_state.dart';
import '../widgets/calorie_history_chart.dart';
import '../widgets/nutrient_text.dart';

/// Histórico de calorias por dia (gráfico + lista), com as médias do período.
class NutritionHistoryPage extends StatelessWidget {
  const NutritionHistoryPage({super.key});

  static const _maxContentWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<NutritionHistoryCubit, NutritionHistoryState>(
          builder: (context, state) {
            final cubit = context.read<NutritionHistoryCubit>();
            final history = state.history;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: RefreshIndicator(
                  color: AppColors.textPrimary,
                  backgroundColor: AppColors.surfaceElevated,
                  onRefresh: cubit.load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Row(
                        children: [
                          CircleIconButton(
                            icon: Icons.chevron_left,
                            tooltip: 'Voltar',
                            size: 38,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Histórico',
                        style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Calorias por dia e as médias dos dias registrados.',
                        style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final range in HistoryRange.values)
                            ChoicePill(
                              label: range.label,
                              selected: state.range == range,
                              height: 36,
                              onTap: () => cubit.rangeChanged(range),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (history == null)
                        _LoadingOrError(state: state)
                      else
                        _HistoryContent(history: history),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HistoryContent extends StatelessWidget {
  const _HistoryContent({required this.history});

  final NutritionHistory history;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final targets = history.targets;

    if (history.loggedDays == 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Text(
          'Nenhum alimento registrado neste período.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: 'Média',
                value: Formatters.calories(history.average.calories),
                detail: targets == null
                    ? null
                    : 'meta ${Formatters.calories(targets.calories.toDouble())}',
              ),
            ),
            Expanded(
              child: _Stat(
                label: 'Na meta',
                value: '${history.daysWithinCalorieTarget} de ${history.loggedDays}',
                detail: 'dias registrados',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: 'Proteína média',
                value: Formatters.grams(history.average.protein.roundToDouble()),
                detail: targets == null ? null : 'meta ${targets.protein} g',
              ),
            ),
            Expanded(
              child: _Stat(
                label: 'Água média',
                value: history.averageWater == 0
                    ? '—'
                    : '${Formatters.integer(history.averageWater.toDouble())} ml',
                detail: targets?.water == null
                    ? null
                    : 'meta ${Formatters.integer(targets!.water!.toDouble())} ml',
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text('CALORIAS POR DIA', style: AppTypography.label),
        const SizedBox(height: 16),
        CalorieHistoryChart(days: history.days, target: targets?.calories),
        const SizedBox(height: 32),
        Text('DIAS', style: AppTypography.label),
        const SizedBox(height: 8),
        // Visão em lista do gráfico: os mesmos valores, do mais recente ao mais antigo.
        for (final day in history.days.reversed) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    Formatters.date(day.date),
                    style: AppTypography.label.copyWith(letterSpacing: 1),
                  ),
                ),
                Expanded(
                  child: day.isLogged
                      ? Text(
                          NutrientText.macros(day.consumed),
                          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                        )
                      : Text(
                          'Sem registro',
                          style: textTheme.bodySmall?.copyWith(color: AppColors.textDisabled),
                        ),
                ),
                Text(
                  day.isLogged ? Formatters.calories(day.consumed.calories) : '—',
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
        const Divider(),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: 4),
        Text(value, style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        if (detail != null)
          Text(detail!, style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final NutritionHistoryState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != NutritionHistoryStatus.failure) {
      return const Padding(
        padding: EdgeInsets.only(top: 96),
        child: Center(
          child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Text(
            state.errorMessage ?? 'Não foi possível carregar o histórico.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.read<NutritionHistoryCubit>().load(),
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
