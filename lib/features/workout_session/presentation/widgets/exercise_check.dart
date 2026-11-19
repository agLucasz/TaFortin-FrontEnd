import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Caixa de status do exercício: vazia, parcial (alguma série feita) ou
/// concluída.
class ExerciseCheck extends StatelessWidget {
  const ExerciseCheck({super.key, required this.isDone, required this.isStarted, this.size = 22});

  final bool isDone;
  final bool isStarted;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDone ? AppColors.textPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: isDone ? null : Border.all(color: AppColors.borderStrong, width: 1.5),
      ),
      alignment: Alignment.center,
      child: isDone
          ? Icon(Icons.check_rounded, size: size * 0.7, color: AppColors.onPrimary)
          : isStarted
          ? Container(
              width: size * 0.36,
              height: size * 0.36,
              decoration: BoxDecoration(
                color: AppColors.textSecondary,
                borderRadius: BorderRadius.circular(2),
              ),
            )
          : null,
    );
  }
}
