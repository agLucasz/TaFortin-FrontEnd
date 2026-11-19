import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';

enum AppLogoVariant {
  /// Símbolo + "TaFortin" + "Treino e dieta".
  full,

  /// Apenas o símbolo do haltere.
  mark,
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 48, this.variant = AppLogoVariant.full});

  final double height;
  final AppLogoVariant variant;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      variant == AppLogoVariant.full ? AppAssets.logo : AppAssets.logoMark,
      height: height,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'TaFortin',
    );
  }
}
