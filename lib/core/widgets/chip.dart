import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Selected-chip fill: solid primary (date/nav filters) or the quieter
/// secondary-container the B6 category row uses (`setCatFilter` selected).
enum PillChipTone { primary, secondary }

/// Pill chip from the Stitch component sheet (`chip-*`), 36px minimum.
///
/// * [selected] — solid [tone] fill (`chip-filter-selected`; B6 category
///   chips pass [PillChipTone.secondary])
/// * [icon] — primary-container with a 16px icon (`chip-with-icon`)
/// * [flat] — unselected uses the quieter surface-container-low without
///   shadow (B6 category row `cf-*` unselected state)
/// * otherwise — surface-container-lowest + `shadow-sm` (`chip-action`)
class PillChip extends StatelessWidget {
  const PillChip(
    this.label, {
    super.key,
    this.selected = false,
    this.tone = PillChipTone.primary,
    this.flat = false,
    this.icon,
    this.onTap,
  });

  final String label;
  final bool selected;
  final PillChipTone tone;
  final bool flat;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (
      Color background,
      Color foreground,
      double horizontal,
      List<BoxShadow> shadow,
    ) = selected
        ? (
            switch (tone) {
              PillChipTone.primary => scheme.primary,
              PillChipTone.secondary => scheme.secondaryContainer,
            },
            switch (tone) {
              PillChipTone.primary => scheme.onPrimary,
              PillChipTone.secondary => scheme.onSecondaryContainer,
            },
            16.0,
            const <BoxShadow>[],
          )
        : icon != null
        ? (
            scheme.primaryContainer,
            scheme.onPrimaryContainer,
            14.0, // px-3.5
            const <BoxShadow>[],
          )
        : flat
        ? (
            scheme.surfaceContainerLow,
            scheme.onSurfaceVariant,
            16.0,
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
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: foreground),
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
            : InkWell(onTap: onTap, borderRadius: radius, child: content),
      ),
    );
  }
}

/// Quiet pill: the surface-container-low companion to [PillChip] — a primary
/// label on the quiet surface with an optional leading icon, tappable when
/// [onTap] is set. The selected, error, neutral and sync states pass their
/// own [background] and [foreground] so one widget covers every quiet pill
/// in the app.
class QuietPill extends StatelessWidget {
  const QuietPill({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.background,
    this.foreground,
    this.iconSize = 16,
    this.minHeight = 36,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.shadow,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  /// Fill, defaults to the quiet surface.
  final Color? background;

  /// Label and icon color, defaults to primary.
  final Color? foreground;

  /// Leading icon size (15 in space cards, 14 in the dense record grid).
  final double iconSize;

  /// Minimum hit height, 36 per the sticker. Pass null for the natural
  /// text-height variant used inside dense cards.
  final double? minHeight;

  final EdgeInsetsGeometry padding;

  /// Optional elevation, the Edit chip carries shadow-sm on white.
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = background ?? scheme.surfaceContainerLow;
    final fg = foreground ?? scheme.primary;
    final radius = BorderRadius.circular(AppTheme.radiusFull);

    Widget content = Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
    if (minHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight!),
        child: content,
      );
    }

    final pill = Material(
      color: bg,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
    if (shadow == null) return pill;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
      child: pill,
    );
  }
}
