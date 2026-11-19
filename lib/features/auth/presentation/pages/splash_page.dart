import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_logo.dart';

/// Exibida enquanto a sessão salva no dispositivo é restaurada.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(height: 72, variant: AppLogoVariant.mark),
            SizedBox(height: 32),
            SizedBox(width: 120, child: LinearProgressIndicator(minHeight: 2)),
          ],
        ),
      ),
    );
  }
}
