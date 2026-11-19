import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Barra de progresso fina e arredondada.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.height = 4});

  /// Entre 0 e 1.
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: height,
        backgroundColor: AppColors.border,
        color: AppColors.textPrimary,
      ),
    );
  }
}
