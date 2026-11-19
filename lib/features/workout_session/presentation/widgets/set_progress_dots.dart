import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Uma bolinha por série: preenchidas até a série atual, vazadas depois.
class SetProgressDots extends StatelessWidget {
  const SetProgressDots({super.key, required this.total, required this.current});

  final int total;

  /// Série em andamento (começando em 1).
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Série $current de $total',
      excludeSemantics: true,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var index = 1; index <= total; index++)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index <= current ? AppColors.textPrimary : Colors.transparent,
                border: index <= current ? null : Border.all(color: AppColors.textDisabled),
              ),
            ),
        ],
      ),
    );
  }
}
