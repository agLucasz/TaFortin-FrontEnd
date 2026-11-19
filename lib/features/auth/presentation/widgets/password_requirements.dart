import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/password_rules.dart';

/// Checklist das regras de senha, atualizado conforme o usuário digita.
class PasswordRequirements extends StatelessWidget {
  const PasswordRequirements({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final requirements = [
      (
        'Mínimo de ${PasswordRules.minimumLength} caracteres',
        PasswordRules.hasMinimumLength(password),
      ),
      ('Uma letra maiúscula', PasswordRules.hasUppercase(password)),
      ('Um número', PasswordRules.hasDigit(password)),
      ('Um caractere especial', PasswordRules.hasSpecialCharacter(password)),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [for (final (label, met) in requirements) _RequirementItem(label: label, met: met)],
    );
  }
}

class _RequirementItem extends StatelessWidget {
  const _RequirementItem({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final color = met ? AppColors.success : AppColors.textMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(met ? Icons.check_circle : Icons.circle_outlined, size: 14, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}
