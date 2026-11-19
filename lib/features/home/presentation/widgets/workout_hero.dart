import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';

class HeroStat {
  const HeroStat({required this.value, this.unit, required this.label});

  final String value;
  final String? unit;
  final String label;
}

/// Destaque da home: treino de hoje, treino em andamento ou rotina vazia.
class WorkoutHero extends StatelessWidget {
  const WorkoutHero({
    super.key,
    required this.overline,
    required this.title,
    this.subtitle,
    this.stats = const [],
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    this.isBusy = false,
  });

  final String overline;
  final String title;
  final String? subtitle;
  final List<HeroStat> stats;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          overline.toUpperCase(),
          style: AppTypography.label.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: textTheme.displaySmall?.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.1,
            letterSpacing: -0.8,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Text(subtitle!, style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
        ],
        if (stats.isNotEmpty) ...[const SizedBox(height: 22), _StatsRow(stats: stats)],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: isBusy ? null : onAction,
          icon: isBusy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.onPrimary),
                )
              : Icon(actionIcon, size: 22),
          label: Text(actionLabel),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final List<HeroStat> stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < stats.length; index++) ...[
            if (index > 0) const VerticalDivider(width: 1),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: index == 0 ? 0 : 16, right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: stats[index].value,
                        style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                        children: [
                          if (stats[index].unit != null)
                            TextSpan(
                              text: ' ${stats[index].unit}',
                              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stats[index].label.toUpperCase(),
                      style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Mesmo formato do [WorkoutHero], exibido enquanto os dados carregam.
class WorkoutHeroSkeleton extends StatelessWidget {
  const WorkoutHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return Semantics(
      label: 'Carregando treino de hoje',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(110, 12),
          const SizedBox(height: 16),
          bar(180, 34),
          const SizedBox(height: 8),
          bar(240, 34),
          const SizedBox(height: 24),
          bar(260, 40),
          const SizedBox(height: 24),
          Container(
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ],
      ),
    );
  }
}
