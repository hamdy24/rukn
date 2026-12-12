import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import 'space_model.dart';
import 'spaces_providers.dart';
import 'spaces_screen.dart';

/// B3 "Membership & Removal" (FR-SPC-02, 04, 05): both cards for every
/// member — Leave behind a confirmation dialog, Delete behind its own.
///
/// Role mapping (D-018): the card a role can't use stays visible but
/// disabled with a caption, matching the design's dual-card layout
/// without dead buttons (RLS only lets owners delete) or the owner-leave
/// orphan the backend has no guard against.
class MembershipScreen extends ConsumerWidget {
  const MembershipScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.value ?? const <Space>[];
    Space? space;
    for (final s in spaces) {
      if (s.id == spaceId) {
        space = s;
        break;
      }
    }

    if (spacesAsync.hasValue && space == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              spacesCenteredHeader(context, l10n.membershipTitle),
              Expanded(
                child: EmptyLedger(
                  art: const CornerArt(),
                  title: l10n.spaceNotFoundTitle,
                  body: l10n.spaceNotFoundBody,
                  action: PillButton(
                    l10n.navHome,
                    variant: PillButtonVariant.tertiary,
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Resolved copy so the cards below promote to non-null inside their
    // tap closures.
    final resolved = space;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            spacesCenteredHeader(context, l10n.membershipTitle),
            Expanded(
              child: resolved == null
                  ? const Center(child: _MembershipSkeleton())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(AppTheme.pageMargin),
                      child: Column(
                        spacing: AppTheme.gutterMd,
                        children: [
                          // Both cards for every member (B3 design +
                          // D-018): the card the role can't use renders
                          // disabled with a caption — no dead buttons and
                          // no owner-leave orphan, while RLS semantics
                          // stay as built (owners delete, others leave).
                          _MembershipCard(
                            icon: Icons.logout,
                            iconBackground: scheme.secondaryContainer,
                            iconForeground: scheme.onSecondaryContainer,
                            title: l10n.leaveSpaceCard(resolved.name),
                            body: l10n.leaveSpaceCardBody,
                            actionLabel: l10n.leaveSpaceAction,
                            borderColor: scheme.outlineVariant,
                            caption: resolved.isOwner
                                ? l10n.leaveSpaceDisabledCaption
                                : null,
                            onAction: resolved.isOwner
                                ? null
                                : () => _confirmLeave(
                                    context,
                                    ref,
                                    l10n,
                                    resolved,
                                  ),
                          ),
                          _MembershipCard(
                            icon: Icons.delete_forever,
                            iconBackground: scheme.errorContainer,
                            iconForeground: scheme.onErrorContainer,
                            title: l10n.deleteSpaceCard,
                            body: l10n.deleteSpaceCardBody,
                            actionLabel: l10n.deleteSpaceAction,
                            borderColor: scheme.error,
                            caption: resolved.isOwner
                                ? null
                                : l10n.deleteSpaceDisabledCaption,
                            onAction: resolved.isOwner
                                ? () => _confirmDelete(
                                    context,
                                    ref,
                                    l10n,
                                    resolved,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLeave(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Space space,
  ) async {
    final confirmed = await _confirm(
      context: context,
      l10n: l10n,
      title: l10n.leaveConfirmTitle(space.name),
      body: l10n.leaveConfirmBody,
      confirmLabel: l10n.leaveSpaceAction,
      border: Theme.of(context).colorScheme.outlineVariant,
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(spacesRepositoryProvider).leaveSpace(spaceId: space.id);
      ref.invalidate(spacesProvider);
      if (!context.mounted) return;
      context.go(AppRoutes.spaces);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Space space,
  ) async {
    final confirmed = await _confirm(
      context: context,
      l10n: l10n,
      title: l10n.deleteConfirmTitle(space.name),
      body: l10n.deleteConfirmBody,
      confirmLabel: l10n.deleteForever,
      border: Theme.of(context).colorScheme.error,
      confirmDestructive: true,
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(spacesRepositoryProvider).deleteSpace(space.id);
      ref.invalidate(spacesProvider);
      if (!context.mounted) return;
      context.go(AppRoutes.spaces);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  /// Styled confirmation dialog (B3: secondary-bordered Leave / error-
  /// bordered Delete, Cancel + a primary PillButton action).
  Future<bool?> _confirm({
    required BuildContext context,
    required AppLocalizations l10n,
    required String title,
    required String body,
    required String confirmLabel,
    required Color border,
    bool confirmDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          backgroundColor: scheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            side: BorderSide(color: border, width: 1.5),
          ),
          title: Text(title, style: theme.textTheme.titleLarge),
          content: Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            AppTheme.gutterLg,
            0,
            AppTheme.gutterLg,
            AppTheme.gutterLg,
          ),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppTheme.gutterSm,
              children: [
                SizedBox(
                  height: 48,
                  child: PillButton(
                    confirmLabel,
                    variant: confirmDestructive
                        ? PillButtonVariant.destructive
                        : PillButtonVariant.primary,
                    onPressed: () => Navigator.pop(dialogContext, true),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: PillButton(
                    l10n.cancel,
                    variant: PillButtonVariant.tertiary,
                    onPressed: () => Navigator.pop(dialogContext, false),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// One membership option: icon disc + title/body + the action pill, with
/// an optional [caption] shown when the pill is disabled for the member's
/// role ([onAction] null → [PillButton]'s disabled treatment).
class _MembershipCard extends StatelessWidget {
  const _MembershipCard({
    required this.icon,
    required this.iconBackground,
    required this.iconForeground,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.borderColor,
    required this.onAction,
    this.caption,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final String title;
  final String body;
  final String actionLabel;
  final Color borderColor;
  final VoidCallback? onAction;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: borderColor),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppTheme.gutterMd,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: iconForeground),
              ),
              const SizedBox(width: AppTheme.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    Text(
                      body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: PillButton(actionLabel, onPressed: onAction),
          ),
          if (caption != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 14, color: scheme.outline),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    caption!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Loading state: one static skeleton card (never a spinner — see
/// [SpacesScreen]'s skeleton rule).
class _MembershipSkeleton extends StatelessWidget {
  const _MembershipSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.gutterLg),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.shadowSm,
          ),
          child: FractionallySizedBox(
            widthFactor: 0.7,
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
