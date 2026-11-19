import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class HomeMenuItem {
  const HomeMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

/// Atalhos em grade de duas colunas, separados por linhas finas.
class HomeMenuGrid extends StatelessWidget {
  const HomeMenuGrid({super.key, required this.items});

  final List<HomeMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (var index = 0; index < items.length; index += 2)
        items.sublist(index, (index + 2).clamp(0, items.length)),
    ];

    return Column(
      children: [
        for (final row in rows) ...[
          const Divider(),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _MenuTile(item: row.first)),
                const VerticalDivider(width: 1),
                Expanded(child: row.length > 1 ? _MenuTile(item: row[1]) : const SizedBox()),
              ],
            ),
          ),
        ],
        const Divider(),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});

  final HomeMenuItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(item.icon, size: 20, color: AppColors.textPrimary),
            const SizedBox(height: 14),
            Text(item.title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              item.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
