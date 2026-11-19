import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Manrope para textos em geral e JetBrains Mono para rótulos técnicos
/// (títulos de campos, legendas, divisores).
abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) {
    return GoogleFonts.manropeTextTheme(base)
        .apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary);
  }

  static TextStyle get button => GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700);

  static TextStyle get input =>
      GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary);

  /// Rótulo de campo, sempre em caixa alta (ex.: `E-MAIL`).
  static TextStyle get label => GoogleFonts.jetBrainsMono(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 2.2,
    color: AppColors.textMuted,
  );

  static TextStyle get caption =>
      GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 1.5, color: AppColors.textDisabled);
}
