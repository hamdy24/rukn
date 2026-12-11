import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import 'space_model.dart';
import 'spaces_providers.dart';
import 'spaces_screen.dart';

/// B3 "Space Details" (FR-SPC-01, 05): identity card (avatar, name,
/// currency · Active Space line, Active badge), the Household Members card
/// with per-member rows (owner can remove others — J-8), the full-width
/// Invite Members action, and the danger row into Membership & Removal.
///
/// The header's Edit pill opens Edit Space (J-3 resolved — the
/// `updateSpace` backend landed in migration 0013). Both roles may edit
/// (FR-SPC-02), so the pill is not role-gated, matching the design.
class SpaceDetailsScreen extends ConsumerWidget {
  const SpaceDetailsScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.value ?? const <Space>[];
    Space? space;
    for (final s in spaces) {
      if (s.id == spaceId) {
        space = s;
        break;
      }
    }

    // Resolved copy so the closures below promote to non-null.
    final resolved = space;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Left-aligned contextual header (back circle + headline).
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                AppTheme.gutterLg,
                AppTheme.pageMargin,
                0,
              ),
              child: Row(
                children: [
                  PillIconButton(
                    icon: Icons.arrow_back,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/spaces'),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  Expanded(
                    child: Text(
                      l10n.spaceDetails,
                      style: theme.textTheme.headlineLarge,
                    ),
                  ),
                  if (space != null) ...[
                    const SizedBox(width: AppTheme.gutterSm),
                    _EditPill(
                      label: l10n.editAction,
                      onTap: () =>
                          context.push('/spaces/details/$spaceId/edit'),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: spacesAsync.hasValue && resolved == null
                  ? EmptyLedger(
                      art: const CornerArt(),
                      title: l10n.spaceNotFoundTitle,
                      body: l10n.spaceNotFoundBody,
                      action: PillButton(
                        l10n.navHome,
                        variant: PillButtonVariant.tertiary,
                        onPressed: () => context.go('/'),
                      ),
                    )
                  : resolved == null
                  ? const Center(child: _DetailsSkeleton())
                  : _details(context, ref, l10n, resolved),
            ),
          ],
        ),
      ),
    );
  }

  Widget _details(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Space space,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final myId = ref.watch(currentUserProvider)?.id;
    final membersAsync = ref.watch(spaceMembersProvider(space.id));
    final members = membersAsync.value ?? const <SpaceMember>[];

    // The overview's active-space resolution decides the Active badge.
    final storedId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final spaces = ref.watch(spacesProvider).value ?? const <Space>[];
    final active =
        spaces.isNotEmpty && resolveActiveSpaceId(spaces, storedId) == space.id;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.pageMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTheme.gutterMd,
        children: [
          // Identity card.
          Container(
            padding: const EdgeInsets.all(AppTheme.gutterLg),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.shadowSm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                spaceAvatar(
                  context,
                  name: space.name,
                  size: 48,
                  fontSize: 20,
                  background: scheme.primary,
                  foreground: scheme.onPrimary,
                ),
                const SizedBox(width: AppTheme.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            space.name,
                            style: theme.textTheme.headlineMedium,
                          ),
                          if (active) StatusBadge(l10n.activeBadge),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          style: AppTheme.monoMdOf(context),
                          children: [
                            TextSpan(
                              text: '${l10n.currencyPrefix} ${space.currency}',
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                            if (active)
                              TextSpan(
                                text: ' · ${l10n.activeSpace}',
                                style: TextStyle(color: scheme.primary),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Household Members card.
          Container(
            padding: const EdgeInsets.all(AppTheme.gutterLg),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.shadowSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.householdMembers(members.length),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.membersEqual,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppTheme.gutterMd),
                if (!membersAsync.hasValue)
                  // Static loading bar (never a spinner — pumpAndSettle).
                  FractionallySizedBox(
                    widthFactor: 0.7,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusFull,
                        ),
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < members.length; i++) ...[
                    if (i > 0) ...[
                      const SizedBox(height: AppTheme.gutterMd),
                      Container(height: 1, color: scheme.outlineVariant),
                      const SizedBox(height: AppTheme.gutterMd),
                    ],
                    _MemberRow(
                      member: members[i],
                      isSelf: members[i].userId == myId,
                      canRemove:
                          space.isOwner &&
                          myId != null &&
                          members[i].userId != myId,
                      avatarBackground: switch (i % 3) {
                        0 => scheme.primary,
                        1 => scheme.secondary,
                        _ => scheme.primaryContainer,
                      },
                      avatarForeground: switch (i % 3) {
                        0 => scheme.onPrimary,
                        1 => scheme.onSecondary,
                        _ => scheme.onPrimaryContainer,
                      },
                      onRemove: () =>
                          _confirmRemove(context, ref, l10n, space, members[i]),
                    ),
                  ],
              ],
            ),
          ),

          // Primary action into the invite surface.
          SizedBox(
            height: 48,
            child: PillButton(
              l10n.inviteMembers,
              onPressed: () =>
                  context.push('/spaces/details/${space.id}/invite'),
            ),
          ),

          // Danger row into Membership & Removal.
          Material(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              onTap: () =>
                  context.push('/spaces/details/${space.id}/membership'),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.gutterLg,
                  vertical: AppTheme.gutterMd,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.leaveOrDelete,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 20, color: scheme.error),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Space space,
    SpaceMember member,
  ) async {
    final name = member.displayName ?? member.email ?? member.userId;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          backgroundColor: scheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            side: BorderSide(color: scheme.error, width: 1.5),
          ),
          title: Text(
            l10n.removeMemberTitle(name),
            style: theme.textTheme.titleLarge,
          ),
          content: Text(
            l10n.removeMemberBody,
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
                    l10n.removeMemberAction,
                    variant: PillButtonVariant.destructive,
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
    if (confirmed != true || !context.mounted) return;
    try {
      await ref
          .read(spacesRepositoryProvider)
          .removeMember(spaceId: space.id, userId: member.userId);
      ref.invalidate(spaceMembersProvider(space.id));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}

/// B3 header Edit pill: lowest surface + shadow-sm + primary label/icon
/// (design `Edit` chip, min-h-40). The sticker sheet's PillChip variants
/// don't cover icon + primary text on white, so the pill is built here —
/// flagged for the Stage 8 component audit.
class _EditPill extends StatelessWidget {
  const _EditPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppTheme.shadowSm,
      ),
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit, size: 16, color: scheme.primary),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: scheme.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One member row: 36px tonal avatar + name (You) + equal-access line,
/// with the owner-only trailing remove action.
class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.isSelf,
    required this.canRemove,
    required this.avatarBackground,
    required this.avatarForeground,
    required this.onRemove,
  });

  final SpaceMember member;
  final bool isSelf;
  final bool canRemove;
  final Color avatarBackground;
  final Color avatarForeground;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final rawName = member.displayName ?? member.email ?? member.userId;
    return Row(
      children: [
        spaceAvatar(
          context,
          name: rawName,
          size: 36,
          fontSize: 15,
          background: avatarBackground,
          foreground: avatarForeground,
        ),
        const SizedBox(width: AppTheme.gutterMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isSelf ? l10n.memberYou(rawName) : rawName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 1),
              Text(
                l10n.memberEqualAccess,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (canRemove)
          PillIconButton(
            icon: Icons.person_remove,
            tooltip: l10n.removeMemberAction,
            onPressed: onRemove,
          ),
      ],
    );
  }
}

/// Loading state: one static skeleton card (never a spinner — see
/// [SpacesScreen]'s skeleton rule).
class _DetailsSkeleton extends StatelessWidget {
  const _DetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 2; i++) ...[
              if (i > 0) const SizedBox(height: AppTheme.gutterMd),
              Container(
                padding: const EdgeInsets.all(AppTheme.gutterLg),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  boxShadow: AppTheme.shadowSm,
                ),
                child: FractionallySizedBox(
                  widthFactor: 0.6,
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
