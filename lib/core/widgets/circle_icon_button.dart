import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Botão redondo com contorno (perfil, voltar).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 42,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        side: const BorderSide(color: AppColors.border),
      ),
      icon: Icon(icon, size: 20, color: AppColors.textSecondary),
    );
  }
}
