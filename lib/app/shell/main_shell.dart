import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_bottom_navigation.dart';

/// Estrutura das telas autenticadas: conteúdo da aba + navegação inferior.
/// A ordem de [items] deve seguir a ordem dos branches no `AppRouter`.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const items = [
    AppBottomNavigationItem(label: 'Início', icon: Icons.home_outlined),
    AppBottomNavigationItem(label: 'Treinos', icon: Icons.fitness_center),
    AppBottomNavigationItem(label: 'Metas', icon: Icons.track_changes),
    AppBottomNavigationItem(label: 'Dieta', icon: Icons.restaurant),
    AppBottomNavigationItem(label: 'Perfil', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavigation(
        items: items,
        currentIndex: navigationShell.currentIndex,
        // Tocar na aba atual volta para a raiz dela.
        onSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
      ),
    );
  }
}
