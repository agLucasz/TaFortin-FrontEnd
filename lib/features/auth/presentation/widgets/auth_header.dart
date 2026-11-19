import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, this.title, this.subtitle});

  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppLogo(height: 52),
        if (title != null) ...[
          const SizedBox(height: 40),
          Text(title!, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        ],
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle!, style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
        ],
      ],
    );
  }
}
