import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pill chip from the Stitch component sheet (`chip-*`), 36px minimum.
///
/// * [selected] — solid primary (`chip-filter-selected`)
/// * [icon] — primary-container with a 16px icon (`chip-with-icon`)
/// * otherwise — surface-container-lowest + `shadow-sm` (`chip-action`)
class PillChip extends StatelessWidget {
  const PillChip(
    this.label, {
    super.key,
    this.selected = false,
    this.icon,
    this.onTap,
  });

  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, Color foreground, double horizontal,
        List<BoxShadow> shadow) = selected
        ? (scheme.primary, scheme.onPrimary, 16.0, const <BoxShadow>[])
        : icon != null
            ? (
                scheme.primaryContainer,
                scheme.onPrimaryContainer,
                14.0, // px-3.5
                const <BoxShadow>[],
              )
            : (
                scheme.surfaceContainerLowest,
                scheme.onSurface,
                16.0,
                AppTheme.shadowSm,
              );

    final Widget content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 36),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6), // gap-1.5
            ],
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );

    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: content,
              ),
      ),
    );
  }
}
