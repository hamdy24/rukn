import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Badge tones from the Stitch component sheet (`badge-*`).
///
/// * [success] — primary-container pill (In Stock)
/// * [warning] — secondary-container pill (Low Stock)
/// * [error] — error-container pill (Out of Stock)
/// * [urgent] — solid secondary pill (Urgent)
enum BadgeTone { success, warning, error, urgent }

/// Pill status badge: `px-3 py-1`, radius-full, `label-sm` text.
/// Renders on any surface; brightness comes from the active theme.
/// [icon] (design badge `error` / `warning` / `check_circle`, 14px) is
/// optional so existing callers stay unchanged.
class StatusBadge extends StatelessWidget {
  const StatusBadge(
    this.label, {
    super.key,
    this.tone = BadgeTone.success,
    this.icon,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, Color foreground) = switch (tone) {
      BadgeTone.success =>
        (scheme.primaryContainer, scheme.onPrimaryContainer),
      BadgeTone.warning =>
        (scheme.secondaryContainer, scheme.onSecondaryContainer),
      BadgeTone.error => (scheme.errorContainer, scheme.onErrorContainer),
      BadgeTone.urgent => (scheme.secondary, scheme.onSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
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
    );
  }
}

/// Count badge: `min-w-24 h-6 px-2`, solid primary, `label-sm` text.
/// [value] is pre-formatted by the caller (`"3"`, `"99+"`).
class CountBadge extends StatelessWidget {
  const CountBadge(this.value, {super.key});

  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Explicit nesting (not Container alignment) so the badge shrink-wraps
    // in loose constraints instead of stretching to a bounded parent.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 24),
        child: SizedBox(
          height: 24,
          child: Align(
            alignment: Alignment.center,
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: scheme.onPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 10px status dot (`badge-dot`). Defaults to the brightness-aware
/// semantic success color; pass [color] for other states.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, this.color, this.semanticLabel});

  final Color? color;

  /// Announced by screen readers (the sticker uses `aria-label`).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color ?? RuknSemanticColors.of(context).success,
        shape: BoxShape.circle,
      ),
    );
    if (semanticLabel == null) return dot;
    return Semantics(container: true, label: semanticLabel, child: dot);
  }
}
