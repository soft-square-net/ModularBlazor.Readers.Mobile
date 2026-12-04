import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'widgets/common.dart';

/// The bottom navigation: home, sections, search, saved.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home),
          label: context.l10n.home,
        ),
        NavigationDestination(
          icon: const Icon(Icons.view_list_outlined),
          selectedIcon: const Icon(Icons.view_list),
          label: context.l10n.sections,
        ),
        NavigationDestination(icon: const Icon(Icons.search), label: context.l10n.search),
        NavigationDestination(
          icon: const Icon(Icons.bookmark_outline),
          selectedIcon: const Icon(Icons.bookmark),
          label: context.l10n.saved,
        ),
      ],
    ),
  );
}
