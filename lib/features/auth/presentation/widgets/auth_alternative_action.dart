import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/labeled_divider.dart';

/// Rodapé `── ou ──` com um botão secundário (ex.: alternar entre login e cadastro).
class AuthAlternativeAction extends StatelessWidget {
  const AuthAlternativeAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LabeledDivider('ou'),
        const SizedBox(height: 32),
        OutlinedButton(onPressed: onPressed, child: Text(label)),
      ],
    );
  }
}
