import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';

/// Divisor horizontal com um texto ao centro (ex.: `── ou ──`).
class LabeledDivider extends StatelessWidget {
  const LabeledDivider(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label, style: AppTypography.caption),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
