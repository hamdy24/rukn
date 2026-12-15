import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../settings/settings_widgets.dart';
import '../spaces/spaces_providers.dart';
import 'notifications_providers.dart';

/// Widget key of the urgent-only switch — exercised by the settings routes
/// test without spelling the string in the finder.
const kPrefUrgentSwitchKey = Key('pref-urgent');

/// Key prefix of a per-space mute switch: prefix + space name.
const kPrefMuteKeyPrefix = 'pref-mute-';

/// B7 Notification Preferences (J-12) — extracted from the Activity screen
/// into its own `/notifications` route. The existing [notificationPrefsProvider]
/// logic (per-space mute + urgent-only) is reused unchanged; push delivery is
/// shown as "Planned" (no FCM IDs yet — permission-gated).
class NotificationPrefsScreen extends ConsumerStatefulWidget {
  const NotificationPrefsScreen({super.key});

  @override
  ConsumerState<NotificationPrefsScreen> createState() =>
      _NotificationPrefsScreenState();
}

class _NotificationPrefsScreenState
    extends ConsumerState<NotificationPrefsScreen> {
  SettingsBannerTone? _banner;
  String? _bannerMessage;

  void _feedback(AppLocalizations l10n, {bool failed = false}) {
    if (!mounted) return;
    setState(() {
      _banner = failed ? SettingsBannerTone.error : SettingsBannerTone.success;
      _bannerMessage = failed ? l10n.prefSaveFailed : l10n.prefsSaved;
    });
  }

  Future<void> _toggleUrgent(bool value, AppLocalizations l10n) async {
    try {
      await ref.read(notificationPrefsProvider.notifier).setUrgentOnly(value);
      _feedback(l10n);
    } catch (_) {
      _feedback(l10n, failed: true);
    }
  }

  Future<void> _toggleMute(String spaceId, AppLocalizations l10n) async {
    try {
      await ref.read(notificationPrefsProvider.notifier).toggleMute(spaceId);
      _feedback(l10n);
    } catch (_) {
      _feedback(l10n, failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final prefs = ref.watch(notificationPrefsProvider).value;
    final spaces = ref.watch(spacesProvider).value ?? const [];
    final user = ref.watch(currentUserProvider);
    final metadataName = (user?.userMetadata?['display_name'] as String?)
        ?.trim();
    final name = (metadataName == null || metadataName.isEmpty)
        ? (user?.email ?? l10n.appTitle)
        : metadataName;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppTheme.gutterLg,
            children: [
              settingsHeader(
                context,
                title: l10n.notificationsTitle,
                subtitle: l10n.notificationsSubtitle(name),
                fallbackPath: AppRoutes.settings,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppTheme.gutterLg,
                  children: [
                    if (_banner != null)
                      SettingsBanner(tone: _banner!, message: _bannerMessage!),

                    // Priority filter
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppTheme.gutterSm,
                      children: [
                        Text(
                          l10n.priorityFilter,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontFamily: AppTheme.displayOf(context),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(AppTheme.gutterMd),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusMd,
                            ),
                            boxShadow: AppTheme.shadowSm,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.urgentOnlyTitle,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.urgentOnlyBody,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppTheme.gutterSm),
                              _PrefSwitch(
                                key: kPrefUrgentSwitchKey,
                                label: l10n.urgentOnlyTitle,
                                value: prefs?.urgentOnly ?? false,
                                onChanged: (v) => _toggleUrgent(v, l10n),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Mute per space
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppTheme.gutterSm,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.mutePerSpace,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFamily: AppTheme.displayOf(context),
                                ),
                              ),
                            ),
                            Text(
                              l10n.independent,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(AppTheme.gutterMd),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusMd,
                            ),
                            boxShadow: AppTheme.shadowSm,
                          ),
                          child: spaces.isEmpty
                              ? Text(
                                  l10n.emptyCornerBody,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (var i = 0; i < spaces.length; i++) ...[
                                      if (i > 0)
                                        Divider(
                                          height: 1,
                                          color: scheme.outlineVariant,
                                        ),
                                      _SpaceMuteRow(
                                        name: spaces[i].name,
                                        currency: spaces[i].currency,
                                        muted:
                                            prefs?.isMuted(spaces[i].id) ??
                                            false,
                                        l10n: l10n,
                                        onChanged: () =>
                                            _toggleMute(spaces[i].id, l10n),
                                      ),
                                    ],
                                    const SizedBox(height: AppTheme.gutterXs),
                                    SettingsNote(child: Text(l10n.muteInfo)),
                                  ],
                                ),
                        ),
                      ],
                    ),

                    // Planned push notifications
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppTheme.gutterSm,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.pushTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFamily: AppTheme.displayOf(context),
                                ),
                              ),
                            ),
                            _PlannedBadge(text: l10n.planned),
                          ],
                        ),
                        SettingsNote(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppTheme.gutterSm,
                            children: [
                              Text(l10n.pushBody),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final label in [
                                    l10n.pushItemAdded,
                                    l10n.pushItemEdited,
                                    l10n.pushItemPurchased,
                                    l10n.pushMemberJoined,
                                  ])
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusFull,
                                        ),
                                      ),
                                      child: Text(
                                        label,
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpaceMuteRow extends StatelessWidget {
  const _SpaceMuteRow({
    required this.name,
    required this.currency,
    required this.muted,
    required this.l10n,
    required this.onChanged,
  });

  final String name;
  final String currency;
  final bool muted;
  final AppLocalizations l10n;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.gutterXs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '$currency · ${muted ? l10n.muted : l10n.activeNotifications}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: muted ? scheme.onSurfaceVariant : scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          _PrefSwitch(
            key: Key('$kPrefMuteKeyPrefix$name'),
            label: '$name · ${l10n.mutePerSpace}',
            value: muted,
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
    );
  }
}

/// Design's 48×28 switch (20px thumb), exposed as a semantics switch.
class _PrefSwitch extends StatelessWidget {
  const _PrefSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      checked: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Container(
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: value ? scheme.primary : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          ),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? scheme.onPrimary : scheme.surfaceContainerLowest,
              shape: BoxShape.circle,
              boxShadow: AppTheme.shadowSm,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlannedBadge extends StatelessWidget {
  const _PlannedBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }
}
