import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import 'inventory_item.dart';

/// No-space guard shared by the pushed B4 surfaces (Add / Edit / Details /
/// Categories): inventory lives inside a space, so an empty Spaces list
/// lands on the corner empty state instead of a broken form.
Widget noSpaceLedger(BuildContext context, AppLocalizations l10n) =>
    EmptyLedger(
      art: const CornerArt(),
      title: l10n.emptyCornerTitle,
      body: l10n.emptyCornerBody,
      action: PillButton(
        l10n.createSpace,
        onPressed: () => context.push(AppRoutes.spaces),
      ),
    );

/// Localized status word (`In Stock` / `Low Stock` / `Out of Stock`).
/// The list card renders it upper-case (design `OUT OF STOCK`); Arabic is
/// unaffected by `toUpperCase`, matching the AR design (`منخفض`).
String statusLabelOf(AppLocalizations l10n, StockStatus status) =>
    switch (status) {
      StockStatus.inStock => l10n.statusInStock,
      StockStatus.lowStock => l10n.statusLowStock,
      StockStatus.outOfStock => l10n.statusOutOfStock,
    };

/// Badge tone pair for a status — the three design tonal fills
/// (primary / secondary / error container) shared by the list pill and
/// the details status buttons.
(Color background, Color foreground) statusToneOf(
  ColorScheme scheme,
  StockStatus status,
) => switch (status) {
  StockStatus.inStock => (scheme.primaryContainer, scheme.onPrimaryContainer),
  StockStatus.lowStock => (
    scheme.secondaryContainer,
    scheme.onSecondaryContainer,
  ),
  StockStatus.outOfStock => (scheme.errorContainer, scheme.onErrorContainer),
};

IconData statusIconOf(StockStatus status) => switch (status) {
  StockStatus.inStock => Icons.check_circle,
  StockStatus.lowStock => Icons.warning,
  StockStatus.outOfStock => Icons.error,
};

/// Buy-priority badge from the B4 list card: urgent = solid secondary +
/// `priority_high`, essential = surface-container + `star`, optional =
/// quiet surface-container-low without an icon. Same widget serves the
/// details card's trailing badge.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge(this.priority, {super.key});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (
      Color background,
      Color foreground,
      IconData? icon,
    ) = switch (priority) {
      Priority.urgent => (
        scheme.secondary,
        scheme.onSecondary,
        Icons.priority_high,
      ),
      Priority.essential => (
        scheme.surfaceContainer,
        scheme.onSurface,
        Icons.star,
      ),
      Priority.optional => (
        scheme.surfaceContainerLow,
        scheme.onSurfaceVariant,
        null,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 3),
          ],
          Text(
            switch (priority) {
              Priority.urgent => l10n.priorityUrgent,
              Priority.essential => l10n.priorityEssential,
              Priority.optional => l10n.priorityOptional,
            },
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

/// Status control on the list card (design `cycleStatus` button): tonal
/// pill, icon + upper-cased status word. [onTap] keeps FR-INV-03's 1-tap
/// cycle — the row itself opens details instead.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.status,
    required this.label,
    this.onTap,
  });

  final StockStatus status;

  /// Pre-localized (and upper-cased by the caller) label.
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = statusToneOf(scheme, status);
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIconOf(status), size: 14, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: foreground),
          ),
        ],
      ),
    );
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    if (onTap == null) {
      return Material(
        color: background,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }
    return Material(
      color: background,
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
  }
}

/// Banner states from the B4 Add/Edit form (`add-banner` / `ed-item-banner`):
/// saved (primary-container), saved offline (secondary-container), failed
/// (error-container). [message] is design copy already localized.
enum SaveBannerTone { success, offline, error }

class SaveBanner extends StatelessWidget {
  const SaveBanner({super.key, required this.tone, required this.message});

  final SaveBannerTone tone;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color background, Color foreground, IconData icon) = switch (tone) {
      SaveBannerTone.success => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.check_circle,
      ),
      SaveBannerTone.offline => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.cloud_off,
      ),
      SaveBannerTone.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: background,
        // design `rounded-md` = 12 (no AppTheme token — literal).
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppTheme.gutterSm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
