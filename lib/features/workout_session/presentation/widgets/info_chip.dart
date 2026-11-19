import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Pílula com um dado do exercício (`4 × 10`, `42,5 kg`, `90s`).
class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.value,
    this.unit,
    this.icon,
    this.onTap,
    this.monospace = false,
    this.semanticLabel,
  });

  final String value;
  final String? unit;
  final IconData? icon;
  final VoidCallback? onTap;

  /// Usa a fonte mono e cor secundária (dados de apoio, como o descanso).
  final bool monospace;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = monospace
        ? AppTypography.caption.copyWith(fontSize: 11, color: AppColors.textSecondary)
        : textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary);
    final radius = BorderRadius.circular(10);

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: AppColors.surfaceElevated,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(value, style: valueStyle),
                if (unit != null) ...[
                  const SizedBox(width: 4),
                  Text(unit!, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
                ],
                if (icon != null) ...[
                  const SizedBox(width: 6),
                  Icon(icon, size: 12, color: AppColors.textMuted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
