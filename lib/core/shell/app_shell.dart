import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../widgets/nav_dock.dart';

/// Floating pill dock over the four ledger destinations (Stitch `fixed
/// bottom-4 inset-x-4 z-20`; the branch pages carry `pb-24` clearance via
/// [NavDock.clearanceOf]). Spaces and Activity stay reachable from the home
/// masthead. `extendBody` floats the body under the dock so content scrolls
/// beneath the pill; SnackBars are unaffected — the messenger delivers them
/// to this root Scaffold, which anchors them above the dock slot.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      // SafeArea lifts the pill above the gesture inset (NavigationBar wraps
      // its own SafeArea the same way); NavDock carries the design's 16px
      // bottom/side insets itself.
      bottomNavigationBar: SafeArea(
        top: false,
        child: NavDock(
          items: [
            NavDockItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
              label: l10n.navHome,
            ),
            NavDockItem(
              icon: Icons.inventory_2_outlined,
              activeIcon: Icons.inventory_2,
              label: l10n.navInventory,
            ),
            NavDockItem(
              icon: Icons.shopping_bag_outlined,
              activeIcon: Icons.shopping_bag,
              label: l10n.navShopping,
            ),
            NavDockItem(
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long,
              label: l10n.navHistory,
            ),
          ],
          selectedIndex: navigationShell.currentIndex,
          onSelected: (index) => navigationShell.goBranch(
            index,
            // Tapping the current tab returns to that branch's root.
            initialLocation: index == navigationShell.currentIndex,
          ),
        ),
      ),
    );
  }
}
