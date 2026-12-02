import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';

/// Material 3 bottom navigation bar (android.md: 3–5 destinations, matched
/// to compact width). Holds the four ledger destinations; Spaces and
/// Activity stay reachable from the home masthead.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      // The board gets its bottom rule: hairline over a raised surface so the
      // last content row never lands on the bar itself. min-sized: Scaffold
      // gives this slot loose height constraints, so a max Column would eat
      // the whole screen.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: theme.colorScheme.outline),
          NavigationBar(
            backgroundColor: theme.colorScheme.surfaceContainer,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              // Tapping the current tab returns to that branch's root.
              initialLocation: index == navigationShell.currentIndex,
            ),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.inventory_2_outlined),
                selectedIcon: const Icon(Icons.inventory_2),
                label: l10n.navInventory,
              ),
              NavigationDestination(
                icon: const Icon(Icons.shopping_cart_outlined),
                selectedIcon: const Icon(Icons.shopping_cart),
                label: l10n.navShopping,
              ),
              NavigationDestination(
                icon: const Icon(Icons.receipt_long_outlined),
                selectedIcon: const Icon(Icons.receipt_long),
                label: l10n.navHistory,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
