import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// One destination in a [NavDock].
class NavDockItem {
  const NavDockItem({required this.icon, this.activeIcon, required this.label});

  final IconData icon;

  /// Filled variant shown on the active pill (the design sets `FILL 1` when
  /// selected and outlined at rest); falls back to [icon].
  final IconData? activeIcon;

  /// Visible on the active pill, tooltip/accessibility name otherwise.
  final String label;
}

/// Floating pill navigation dock (sticker sheet, batch-1 home; width cap
/// from batch-4): inset 16px from the bottom and sides, capped at 358px and
/// centered on wide viewports, surface-container-lowest pill with
/// `shadow-md` and 6px inner padding. Active item = solid-primary pill
/// (44px min height, `px-4 py-2`, filled icon 20 + `label-lg`); inactive =
/// 44×44 outlined icon button (icon 22, on-surface-variant) with a tooltip.
///
/// Layout follows text direction (RTL mirrors the whole row). Responsive by
/// construction (D-012): content-sized pill + fixed 44px icon buttons fit
/// the 320px floor.
class NavDock extends StatelessWidget {
  const NavDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  }) : assert(selectedIndex >= 0);

  final List<NavDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Design width cap for the pill (`max-w-[358px]`, batch-4 dock).
  static const double _maxWidth = 358;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return Padding(
      // inset-x-4 bottom-4
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        0,
        AppTheme.pageMargin,
        AppTheme.pageMargin,
      ),
      // w-[calc(100%-32px)] max-w-[358px] + left-1/2 -translate-x-1/2: the
      // pill keeps the 16px gutters, caps at the design width, and stays
      // centered on wide (tablet) viewports (D-012). A Row centers without
      // expanding: Center/Align fill bounded constraints in both axes and
      // would make the dock slot screen-height tall. The Flexible (loose)
      // bounds the pill to the Row's width — a non-flex child would get
      // unbounded main-axis constraints and overflow the 320px floor.
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: radius,
                  boxShadow: AppTheme.shadowMd,
                ),
                child: Material(
                  color: scheme.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(borderRadius: radius),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(6), // p-1.5
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (var i = 0; i < items.length; i++)
                          // Flexible (loose) bounds the active pill so its label can
                          // ellipsize at the 320px floor while still hugging content.
                          if (i == selectedIndex)
                            Flexible(
                              child: _DockItem(
                                item: items[i],
                                active: true,
                                onTap: () => onSelected(i),
                              ),
                            )
                          else
                            _DockItem(
                              item: items[i],
                              active: false,
                              onTap: () => onSelected(i),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom clearance for scroll content that ends above the dock: under
  /// `Scaffold.extendBody` the body's bottom [MediaQuery] padding equals the
  /// dock slot height (pill + 16px inset + system inset), so adding the
  /// design's 24px gap yields exactly the page wrapper's `pb-24` (96px) at
  /// zero inset and scales with the system inset — the last row always
  /// clears the pill.
  static double clearanceOf(BuildContext context) =>
      MediaQuery.of(context).padding.bottom + 24;

  /// The four ledger destinations (shell dock + the B3 quick-switch sheet,
  /// which keeps the dock reachable while the sheet is open).
  static List<NavDockItem> ledgerItems(AppLocalizations l10n) => [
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
  ];
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final NavDockItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    if (active) {
      return Material(
        color: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              // px-4 py-2
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.activeIcon ?? item.icon,
                    size: 20,
                    color: scheme.onPrimary,
                  ),
                  const SizedBox(width: 6), // gap-1.5
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Tooltip(
      message: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          // widthFactor/heightFactor keep this shrink-wrapped: a bare Center
          // would expand to the tallest loose constraint it is offered.
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Icon(item.icon, size: 22, color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
