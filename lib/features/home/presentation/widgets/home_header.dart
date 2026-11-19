import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/circle_icon_button.dart';

/// Saudação ("Boa tarde, João") e atalho para o perfil.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.name,
    required this.now,
    required this.onProfilePressed,
  });

  final String? name;
  final DateTime now;
  final VoidCallback onProfilePressed;

  static String greetingFor(DateTime time) {
    if (time.hour >= 5 && time.hour < 12) {
      return 'Bom dia';
    }
    if (time.hour >= 12 && time.hour < 18) {
      return 'Boa tarde';
    }
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final firstName = name?.trim().split(RegExp(r'\s+')).first;
    final hasName = firstName != null && firstName.isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasName ? '${greetingFor(now)},' : greetingFor(now),
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
              if (hasName)
                Text(
                  firstName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
        CircleIconButton(
          icon: Icons.person_outline,
          tooltip: 'Perfil',
          onPressed: onProfilePressed,
        ),
      ],
    );
  }
}
