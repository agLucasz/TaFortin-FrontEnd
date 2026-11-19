import 'package:material_ui/material_ui.dart';

/// Paleta oficial do TaFortin. Toda cor usada no app deve vir daqui
/// (diretamente ou via `Theme.of(context).colorScheme`).
abstract final class AppColors {
  // Superfícies, da mais escura para a mais clara.
  static const background = Color(0xFF0A0A0A);
  static const surface = Color(0xFF141414);
  static const surfaceElevated = Color(0xFF1C1C1C);

  // Bordas e divisores.
  static const border = Color(0xFF262626);
  static const borderStrong = Color(0xFF3D3D3D);

  // Texto.
  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFFA3A3A3);
  static const textMuted = Color(0xFF6E7C82);
  static const textDisabled = Color(0xFF4A4A4A);

  // Ação principal (botão claro sobre fundo escuro).
  static const primary = Color(0xFFF5F5F5);
  static const onPrimary = Color(0xFF0A0A0A);

  // Semânticas.
  static const success = Color(0xFF4ADE80);
  static const warning = Color(0xFFFBBF24);
  static const info = Color(0xFF60A5FA);
  static const error = Color(0xFFF87171);
  static const errorSurface = Color(0xFF2A1416);
}
