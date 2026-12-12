import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/chip.dart';
import '../../core/widgets/nav_dock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import 'space_model.dart';
import 'spaces_providers.dart';

/// Batch-3 "Spaces Overview" (FR-SPC-01, 03, 04, 05): secondary top bar
/// (back + title/subtitle + locale pill), the Create/Join action row, the
/// active-space card (2px primary ring, invite code + Invite), the quieter
/// Switch cards, and the design's skeleton/empty/network-error states —
/// plus the B3 Home quick-switch bottom sheet ([showSpaceSwitchSheet]).
class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final storedId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final email = ref.watch(currentUserProvider)?.email;
    final activeId = switch (spacesAsync) {
      AsyncData(:final value) when value.isNotEmpty => resolveActiveSpaceId(
        value,
        storedId,
      ),
      _ => '',
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Secondary top app bar: back circle + title/subtitle + locale.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                AppTheme.gutterLg,
                AppTheme.pageMargin,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PillIconButton(
                    icon: Icons.arrow_back,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go(AppRoutes.home),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.spacesTitle,
                          style: theme.textTheme.headlineLarge,
                        ),
                        Text(
                          l10n.spacesSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PillChip(
                    l10n.languageToggle,
                    flat: true,
                    onTap: () => ref.read(localeProvider.notifier).toggle(),
                  ),
                ],
              ),
            ),

            // Primary actions row (design grid-cols-2 gap-8).
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                AppTheme.gutterMd,
                AppTheme.pageMargin,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: PillButton(
                      l10n.createSpace,
                      icon: Icons.add,
                      onPressed: () => context.push(AppRoutes.spacesCreate),
                    ),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  Expanded(
                    child: PillButton(
                      l10n.joinSpace,
                      icon: Icons.group_add,
                      variant: PillButtonVariant.secondary,
                      onPressed: () => context.push(AppRoutes.spacesJoin),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: spacesAsync.when(
                loading: () => const _SpacesSkeleton(),
                error: (_, _) => _SpacesErrorCard(
                  onRetry: () => ref.invalidate(spacesProvider),
                ),
                data: (spaces) {
                  if (spaces.isEmpty) {
                    return const Center(child: _SpacesEmptyCard());
                  }
                  // Position among the non-active cards drives the tonal
                  // avatar cycle (design: secondary → surface).
                  final activeIndex = spaces.indexWhere(
                    (s) => s.id == activeId,
                  );
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      AppTheme.gutterMd,
                      AppTheme.pageMargin,
                      AppTheme.gutterMd,
                    ),
                    itemCount: spaces.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppTheme.gutterMd),
                    itemBuilder: (context, index) {
                      final space = spaces[index];
                      final active = space.id == activeId;
                      final otherIndex = activeIndex < 0 || index < activeIndex
                          ? index
                          : index - 1;
                      final memberCount = ref
                          .watch(spaceMembersProvider(space.id))
                          .value
                          ?.length;
                      if (active) {
                        return _ActiveSpaceCard(
                          space: space,
                          memberCount: memberCount,
                          onDetails: () =>
                              context.push(AppRoutes.spaceDetails(space.id)),
                        );
                      }
                      return _OtherSpaceCard(
                        space: space,
                        memberCount: memberCount,
                        avatarBackground: otherIndex.isEven
                            ? scheme.secondaryContainer
                            : scheme.surfaceContainer,
                        avatarForeground: otherIndex.isEven
                            ? scheme.onSecondaryContainer
                            : scheme.onSurface,
                        onSwitch: () => ref
                            .read(lastActiveSpaceIdProvider.notifier)
                            .select(space.id),
                      );
                    },
                  );
                },
              ),
            ),

            // U9: the signed-in identity lives with space membership (kept
            // from the old screen — B3 has no slot for it, so it rides the
            // overview footer).
            if (email != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  AppTheme.gutterSm,
                  AppTheme.pageMargin,
                  AppTheme.gutterMd,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.signedInAs(email),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Members · currency line under a Space name (design drops the item count
/// — no per-space item count exists without a new backend read).
String _spaceLine(
  AppLocalizations l10n,
  Space space,
  int? memberCount, {
  required bool active,
}) {
  return [
    if (memberCount != null) l10n.membersCount(memberCount),
    if (active) l10n.currencyPrefix,
    space.currency,
  ].join(' · ');
}

/// B3 identity disc: first character of a Space/member name on a tonal
/// circle (44px cards, 48px details, 40px sheet rows, 36px member rows).
Widget spaceAvatar(
  BuildContext context, {
  required String name,
  required double size,
  required double fontSize,
  required Color background,
  required Color foreground,
}) {
  final trimmed = name.trim();
  final initial = trimmed.isEmpty
      ? '·'
      : String.fromCharCode(trimmed.runes.first);
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, shape: BoxShape.circle),
    child: Center(
      child: Text(
        initial,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontFamily: AppTheme.displayOf(context),
          fontSize: fontSize,
          height: 1,
          color: foreground,
        ),
      ),
    ),
  );
}

/// B3 centered sub-header (back circle + centered `title-md` title on the
/// display face + balancing spacer) shared by the Create / Join / Invite /
/// Membership screens.
Widget spacesCenteredHeader(BuildContext context, String title) {
  final theme = Theme.of(context);
  return Padding(
    padding: const EdgeInsets.fromLTRB(
      AppTheme.pageMargin,
      AppTheme.gutterLg,
      AppTheme.pageMargin,
      0,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PillIconButton(
          icon: Icons.arrow_back,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
        const SizedBox(width: AppTheme.gutterSm),
        Expanded(
          child: Center(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: AppTheme.displayOf(context),
              ),
            ),
          ),
        ),
        const SizedBox(width: 44), // w-11 spacer balancing the back circle
      ],
    ),
  );
}

/// Quiet surface pill (design `chip`-sized action: Invite / Switch /
/// Manage all / Retry) — primary label on surface-container-low.
class _QuietPill extends StatelessWidget {
  const _QuietPill({
    required this.label,
    required this.onTap,
    this.icon,
    this.background,
    this.color,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? background;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = color ?? scheme.primary;
    return Material(
      color: background ?? scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Active Space card: 2px primary ring, Active badge, members/currency,
/// hairline footer with the invite code + Invite action.
class _ActiveSpaceCard extends StatelessWidget {
  const _ActiveSpaceCard({
    required this.space,
    required this.memberCount,
    required this.onDetails,
  });

  final Space space;
  final int? memberCount;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: scheme.primary, width: 2),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              spaceAvatar(
                context,
                name: space.name,
                size: 44,
                fontSize: 18,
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
                        Text(space.name, style: theme.textTheme.titleMedium),
                        StatusBadge(l10n.activeBadge),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _spaceLine(l10n, space, memberCount, active: true),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              PillIconButton(
                icon: Icons.chevron_right,
                tooltip: l10n.spaceDetails,
                onPressed: onDetails,
              ),
            ],
          ),
          if (space.inviteCode != null) ...[
            const SizedBox(height: AppTheme.gutterMd),
            Container(height: 1, color: scheme.outlineVariant),
            const SizedBox(height: AppTheme.gutterSm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text.rich(
                  TextSpan(
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    children: [
                      TextSpan(text: '${l10n.codeLabel} '),
                      TextSpan(
                        text: space.inviteCode,
                        style: AppTheme.monoMdOf(
                          context,
                        )?.copyWith(color: scheme.onSurface),
                      ),
                    ],
                  ),
                ),
                _QuietPill(
                  label: l10n.inviteAction,
                  icon: Icons.person_add,
                  onTap: () =>
                      context.push(AppRoutes.spaceInvite(space.id)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Non-active Space card: tonal avatar + Switch pill (activates in place).
class _OtherSpaceCard extends StatelessWidget {
  const _OtherSpaceCard({
    required this.space,
    required this.memberCount,
    required this.avatarBackground,
    required this.avatarForeground,
    required this.onSwitch,
  });

  final Space space;
  final int? memberCount;
  final Color avatarBackground;
  final Color avatarForeground;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return LedgerCard(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            spaceAvatar(
              context,
              name: space.name,
              size: 44,
              fontSize: 18,
              background: avatarBackground,
              foreground: avatarForeground,
            ),
            const SizedBox(width: AppTheme.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(space.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    _spaceLine(l10n, space, memberCount, active: false),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.gutterSm),
            _QuietPill(label: l10n.switchAction, onTap: onSwitch),
          ],
        ),
      ],
    );
  }
}

/// Loading state: the design's static skeleton cards (never a spinner —
/// an indeterminate loader would hang `pumpAndSettle` in tests).
class _SpacesSkeleton extends StatelessWidget {
  const _SpacesSkeleton();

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppTheme.gutterSm,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.66,
                      child: Container(
                        height: 16,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusFull,
                          ),
                        ),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: 0.45,
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusFull,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Network-error state (design `sp-error`): error-container card + Retry.
class _SpacesErrorCard extends StatelessWidget {
  const _SpacesErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.gutterLg),
          decoration: BoxDecoration(
            color: scheme.errorContainer,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppTheme.gutterSm,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.wifi_off,
                    size: 20,
                    color: scheme.onErrorContainer,
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  Expanded(
                    child: Text(
                      l10n.spacesErrorTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                l10n.spacesErrorBody,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _QuietPill(
                  label: l10n.retry,
                  background: scheme.surfaceContainerLowest,
                  color: scheme.error,
                  onTap: onRetry,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty state (design `sp-empty`): icon disc + official copy — the
/// Create/Join action row above already answers "how do I start?".
class _SpacesEmptyCard extends StatelessWidget {
  const _SpacesEmptyCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppTheme.pageMargin),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.gutterXl),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.home_work,
                size: 28,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppTheme.gutterLg),
            Text(
              l10n.spacesEmptyTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppTheme.gutterXs),
            Text(
              l10n.spacesEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// B3 "Home Space Quick-Switch Sheet": dimmed home behind, drag handle,
/// header with Manage all, the Space rows (active = ring + check), the
/// Create/Join actions, and the ledger dock kept reachable inside the
/// sheet (design keeps the 4-item navigation visible while switching).
Future<void> showSpaceSwitchSheet(
  BuildContext context, {
  int currentIndex = 0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _QuickSwitchSheet(currentIndex: currentIndex),
  );
}

class _QuickSwitchSheet extends ConsumerWidget {
  const _QuickSwitchSheet({required this.currentIndex});

  final int currentIndex;

  static const _dockPaths = [
    AppRoutes.home,
    AppRoutes.inventory,
    AppRoutes.shopping,
    AppRoutes.history,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final storedId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final router = GoRouter.of(context);
    final spaces = spacesAsync.value ?? const <Space>[];
    final activeId = spaces.isEmpty
        ? ''
        : resolveActiveSpaceId(spaces, storedId);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
        boxShadow: AppTheme.shadowMd,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pageMargin,
            AppTheme.gutterMd,
            AppTheme.pageMargin,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle.
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.gutterMd),
              // Sheet header.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.switchSpaceTitle,
                          style: theme.textTheme.headlineLarge,
                        ),
                        Text(
                          l10n.switchSpaceSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  _QuietPill(
                    label: l10n.manageAll,
                    onTap: () {
                      Navigator.pop(context);
                      router.push(AppRoutes.spaces);
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.gutterMd),
              // Space list (bounded so tall lists scroll inside the sheet).
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                ),
                child: SingleChildScrollView(
                  child: spacesAsync.when(
                    loading: () => Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppTheme.gutterSm,
                      children: [
                        for (var i = 0; i < 2; i++)
                          Container(
                            padding: const EdgeInsets.all(AppTheme.gutterMd),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                            ),
                            child: FractionallySizedBox(
                              widthFactor: 0.6,
                              child: Container(
                                height: 14,
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusFull,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    error: (_, _) => Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.gutterMd,
                      ),
                      child: Text(
                        l10n.spacesErrorBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                    data: (data) {
                      if (data.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.gutterMd,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.spacesEmptyTitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppTheme.gutterXs),
                              Text(
                                l10n.spacesEmptyBody,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      final activeIndex = data.indexWhere(
                        (s) => s.id == activeId,
                      );
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppTheme.gutterSm,
                        children: [
                          for (var i = 0; i < data.length; i++)
                            // Per-iteration binding for the tap closure +
                            // tonal cycle over the non-active rows.
                            Builder(
                              builder: (context) {
                                final idx = i;
                                final space = data[idx];
                                final isActive = idx == activeIndex;
                                final otherIndex =
                                    activeIndex < 0 || idx < activeIndex
                                    ? idx
                                    : idx - 1;
                                return _QuickSpaceRow(
                                  space: space,
                                  active: isActive,
                                  memberCount: ref
                                      .watch(spaceMembersProvider(space.id))
                                      .value
                                      ?.length,
                                  avatarBackground: otherIndex.isEven
                                      ? scheme.secondaryContainer
                                      : scheme.surfaceContainer,
                                  avatarForeground: otherIndex.isEven
                                      ? scheme.onSecondaryContainer
                                      : scheme.onSurface,
                                  onTap: () {
                                    ref
                                        .read(
                                          lastActiveSpaceIdProvider.notifier,
                                        )
                                        .select(space.id);
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.gutterSm),
              // Quick actions: Create or Join.
              Row(
                children: [
                  Expanded(
                    child: PillButton(
                      l10n.createSpace,
                      icon: Icons.add,
                      onPressed: () {
                        Navigator.pop(context);
                        router.push(AppRoutes.spacesCreate);
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  Expanded(
                    child: PillButton(
                      l10n.joinWithCode,
                      icon: Icons.group_add,
                      variant: PillButtonVariant.secondary,
                      onPressed: () {
                        Navigator.pop(context);
                        router.push(AppRoutes.spacesJoin);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.gutterXs),
              // 4-item dock preserved inside the sheet.
              NavDock(
                items: NavDock.ledgerItems(l10n),
                selectedIndex: currentIndex,
                onSelected: (index) {
                  Navigator.pop(context);
                  router.go(_dockPaths[index.clamp(0, _dockPaths.length - 1)]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row of the quick-switch list: active = primary-tinted + ring +
/// filled check; the rest = quiet surface + chevron.
class _QuickSpaceRow extends StatelessWidget {
  const _QuickSpaceRow({
    required this.space,
    required this.active,
    required this.memberCount,
    required this.avatarBackground,
    required this.avatarForeground,
    required this.onTap,
  });

  final Space space;
  final bool active;
  final int? memberCount;
  final Color avatarBackground;
  final Color avatarForeground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppTheme.radiusMd);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: active
            ? scheme.primaryContainer.withValues(alpha: 0.5)
            : scheme.surfaceContainerLow,
        borderRadius: radius,
        border: active ? Border.all(color: scheme.primary, width: 2) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.gutterMd),
            child: Row(
              children: [
                spaceAvatar(
                  context,
                  name: space.name,
                  size: 40,
                  fontSize: 16,
                  background: active ? scheme.primary : avatarBackground,
                  foreground: active ? scheme.onPrimary : avatarForeground,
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
                          Text(space.name, style: theme.textTheme.titleMedium),
                          if (active)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusFull,
                                ),
                              ),
                              child: Text(
                                l10n.activeBadge,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onPrimary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _spaceLine(l10n, space, memberCount, active: false),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.gutterSm),
                active
                    ? Icon(Icons.check_circle, size: 22, color: scheme.primary)
                    : Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
