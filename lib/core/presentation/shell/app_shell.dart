import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/ar_strings.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today_outlined), label: ArStrings.today),
          NavigationDestination(icon: Icon(Icons.people_outline), label: ArStrings.owners),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: ArStrings.inventory),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: ArStrings.more),
        ],
      ),
    );
  }
}
