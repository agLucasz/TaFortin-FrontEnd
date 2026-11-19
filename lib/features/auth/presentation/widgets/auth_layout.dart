import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Layout comum das telas de autenticação: conteúdo alinhado ao topo,
/// rolável e com largura limitada em telas grandes (web/desktop).
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child});

  static const _maxWidth = 420.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 56, 28, 32),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
