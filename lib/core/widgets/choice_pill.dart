import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Pílula selecionável (filtros e opções curtas). Sem [height], ocupa a altura
/// dada pelo pai.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);

    final pill = Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surfaceElevated,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.onPrimary : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return height == null ? pill : SizedBox(height: height, child: pill);
  }
}
