import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Card surfaces from the Stitch component sheet (`card-*`).
///
/// * [elevated] — surface-container-lowest, `p-gutter-lg`, gap 8, shadow-sm
/// * [action] — solid primary, `p-gutter-xl`, gap 16, shadow-sm (style the
///   content yourself with on-primary / primary-container text)
/// * [interactive] — surface-container-low, `p-gutter-xl`, no shadow, tappable
enum LedgerCardVariant { elevated, action, interactive }

/// Rounded-24 card shell (radius grows with surface — designMd).
///
/// [children] lay out like CSS block children: vertical with the variant's
/// gap for [elevated]/[action] (first child expands like a block, so a
/// divider container spans the card), horizontal for [interactive] (first
/// child expanded so the trailing block pins right). Wrap shrink-wrapped
/// widgets (chips, badges) in a Row/Align if they should not stretch.
class LedgerCard extends StatelessWidget {
  const LedgerCard({
    super.key,
    required this.children,
    this.variant = LedgerCardVariant.elevated,
    this.onTap,
    this.padding,
    this.spacing,
  });

  final List<Widget> children;
  final LedgerCardVariant variant;

  /// Tappable card (the sticker's interactive variant; works for any variant).
  final VoidCallback? onTap;

  /// Overrides the variant's default padding.
  final EdgeInsetsGeometry? padding;

  /// Overrides the variant's default gap between [children].
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, EdgeInsetsGeometry pad, double gap,
        List<BoxShadow> shadow) = switch (variant) {
      LedgerCardVariant.elevated => (
          scheme.surfaceContainerLowest,
          const EdgeInsets.all(AppTheme.gutterLg),
          AppTheme.gutterSm,
          AppTheme.shadowSm,
        ),
      LedgerCardVariant.action => (
          scheme.primary,
          const EdgeInsets.all(AppTheme.gutterXl),
          AppTheme.gutterLg,
          AppTheme.shadowSm,
        ),
      LedgerCardVariant.interactive => (
          scheme.surfaceContainerLow,
          const EdgeInsets.all(AppTheme.gutterXl),
          AppTheme.gutterMd,
          const [],
        ),
    };

    final effectivePad = padding ?? pad;
    final effectiveGap = spacing ?? gap;

    final Widget content = variant == LedgerCardVariant.interactive
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: effectiveGap,
            children: [
              Expanded(child: children.first),
              ...children.skip(1),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: effectiveGap,
            children: children,
          );

    final radius = BorderRadius.circular(AppTheme.radiusLg);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: effectivePad, child: content)
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: effectivePad, child: content),
              ),
      ),
    );
  }
}
