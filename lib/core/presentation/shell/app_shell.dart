import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/ar_strings.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/app_bottom_sheet.dart';
import 'quick_add_sheet.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final selected = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: _GradientFab(onPressed: () => _openQuickAdd(context)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == selected),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded, color: tokens.primary),
            label: ArStrings.today,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people_rounded, color: tokens.primary),
            label: ArStrings.owners,
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded, color: tokens.primary),
            label: ArStrings.inventory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more_horiz_rounded, color: tokens.primary),
            label: ArStrings.more,
          ),
        ],
      ),
    );
  }

  void _openQuickAdd(BuildContext context) {
    AppBottomSheet.show<void>(
      context: context,
      child: QuickAddSheet(
        onSelect: (path) {
          Navigator.of(context).pop();
          _navigateQuickAdd(context, path);
        },
      ),
    );
  }

  void _navigateQuickAdd(BuildContext context, String path) {
    switch (path) {
      case '/owners':
        navigationShell.goBranch(1);
      case '/inventory':
        navigationShell.goBranch(2);
      default:
        context.push(path);
    }
  }
}

class _GradientFab extends StatelessWidget {
  const _GradientFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      elevation: 4,
      shadowColor: tokens.primary.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: tokens.primaryGradient),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              Icons.add_rounded,
              color: tokens.onPrimary,
              semanticLabel: ArStrings.quickAdd,
            ),
          ),
        ),
      ),
    );
  }
}
