import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Placeholder rule of a loading skeleton: a full-round bar at [widthFactor]
/// of the parent width. The default tone is the raised surface, [tone]
/// overrides it for a dimmer second line.
class SkeletonBar extends StatelessWidget {
  const SkeletonBar({
    super.key,
    this.widthFactor = 1,
    this.height = 14,
    this.tone,
  });

  /// Fraction of the available width the bar occupies (0…1).
  final double widthFactor;

  /// Bar height in logical pixels.
  final double height;

  /// Fill color, defaults to the raised surface.
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: tone ?? scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
      ),
    );
  }
}

/// Placeholder disc of a loading skeleton: avatar or hero-icon stand-in.
class SkeletonCircle extends StatelessWidget {
  const SkeletonCircle({super.key, this.size = 56, this.tone});

  /// Diameter in logical pixels.
  final double size;

  /// Fill color, defaults to the raised surface.
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone ?? scheme.surfaceContainerHigh,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Ruled skeleton card: lowest surface with the lg radius and sm shadow,
/// ready for [SkeletonBar] and [SkeletonCircle] children.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    this.padding = const EdgeInsets.all(AppTheme.gutterLg),
    required this.child,
  });

  /// Inner padding, gutter-lg by default (gutter-xl for the hero card).
  final EdgeInsetsGeometry padding;

  /// Placeholder content, usually bars stacked in a column.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowSm,
      ),
      child: child,
    );
  }
}

/// Loading page for [SkeletonCard]s: centered inside the page margin with
/// the cards stacked and a gutter-md gap between them. Static by design —
/// an indeterminate spinner would hang `pumpAndSettle` in tests.
class SkeletonPage extends StatelessWidget {
  const SkeletonPage({super.key, required this.cards});

  /// The skeleton cards to show while the stream resolves.
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(height: AppTheme.gutterMd),
              cards[i],
            ],
          ],
        ),
      ),
    );
  }
}
