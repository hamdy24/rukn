import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One destination in a [NavDock].
class NavDockItem {
  const NavDockItem({required this.icon, required this.label});

  final IconData icon;

  /// Visible on the active pill, tooltip/accessibility name otherwise.
  final String label;
}

/// Floating pill navigation dock (sticker sheet, batch-1 home):
/// inset 16px from the bottom and sides, surface-container-lowest pill with
/// `shadow-md` and 6px inner padding. Active item = solid-primary pill
/// (44px min height, `px-4 py-2`, icon 20 + `label-lg`); inactive = 44×44
/// icon button (icon 22, on-surface-variant) with a tooltip.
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
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({required this.item, required this.active, required this.onTap});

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
                  Icon(item.icon, size: 20, color: scheme.onPrimary),
                  const SizedBox(width: 6), // gap-1.5
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: scheme.onPrimary),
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
