import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/locale_codes.dart';
import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_providers.dart';
import '../walkthrough/walkthrough_providers.dart';
import 'settings_widgets.dart';

/// One-shot pending count for the header's informative sync pill (the
/// design's cycleable states are preview-only — no connectivity signal,
/// D-008; the queue count is the real state).
final _settingsQueuedProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(offlineQueueProvider).pendingCount(),
);

/// About-row version line — matches pubspec's `version` (major.minor.patch).
const _kAppVersionLabel = 'v1.0.0';

/// B8 Settings & Sign Out (J-11 / J-20): the home gear now opens this real
/// screen. Account / Preferences / Active Space / About groups follow the
/// design; language, sign-out and replay moved here from the old home popup.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final spaces = ref.watch(spacesProvider).value ?? const [];
    final storedId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final spaceId = resolveActiveSpaceId(spaces, storedId);
    Space? activeSpace;
    for (final s in spaces) {
      if (s.id == spaceId) {
        activeSpace = s;
        break;
      }
    }
    final queued = ref.watch(_settingsQueuedProvider).value ?? 0;

    final displayName = (user?.userMetadata?['display_name'] as String?)
        ?.trim();
    final name = (displayName == null || displayName.isEmpty)
        ? (user?.email ?? l10n.appTitle)
        : displayName;
    final locale = Localizations.localeOf(context).languageCode;
    final languageValue = locale == kLocaleAr
        ? l10n.langNameArabic
        : l10n.langNameEnglish;
    final themeValue = switch (ref.watch(themeModeProvider).value) {
      ThemeMode.light => l10n.themeLight,
      ThemeMode.dark => l10n.themeDark,
      _ => l10n.themeSystem,
    };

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
                title: l10n.settingsTitle,
                subtitle: l10n.settingsSubtitle,
                fallbackPath: AppRoutes.home,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppTheme.gutterLg,
                  children: [
                    _SyncPill(count: queued),

                    // Account
                    SettingsSection(
                      title: l10n.accountGroup,
                      rows: [
                        SettingsRow(
                          icon: Icons.person,
                          label: name,
                          value: user?.email ?? l10n.emailPassword,
                          onTap: () => context.push(AppRoutes.settingsProfile),
                        ),
                        SettingsRow(
                          icon: Icons.edit,
                          label: l10n.editProfile,
                          onTap: () =>
                              context.push(AppRoutes.settingsProfileEdit),
                        ),
                        SettingsRow(
                          icon: Icons.account_circle,
                          label: l10n.googleSignIn,
                          trailing: _PlannedBadge(text: l10n.planned),
                        ),
                        SettingsRow(
                          icon: Icons.logout,
                          label: l10n.signOut,
                          destructive: true,
                          onTap: () => _confirmSignOut(context, ref),
                        ),
                      ],
                    ),

                    // Preferences
                    SettingsSection(
                      title: l10n.preferencesGroup,
                      rows: [
                        SettingsRow(
                          icon: Icons.translate,
                          label: l10n.language,
                          value: languageValue,
                          onTap: () => context.push(AppRoutes.settingsLanguage),
                        ),
                        SettingsRow(
                          icon: Icons.palette,
                          label: l10n.appearance,
                          value: themeValue,
                          onTap: () => context.push(AppRoutes.settingsLanguage),
                        ),
                        SettingsRow(
                          icon: Icons.notifications,
                          label: l10n.notificationPrefs,
                          onTap: () => context.push(AppRoutes.notifications),
                        ),
                        // J-10: moved off Home, reachable here instead.
                        SettingsRow(
                          icon: Icons.replay,
                          label: l10n.replayTitle,
                          value: l10n.replaySubtitle,
                          onTap: () => _replayIntro(context, ref),
                        ),
                      ],
                    ),

                    // Active household space (separate from personal prefs)
                    if (activeSpace != null)
                      SettingsSection(
                        title: l10n.activeHouseholdSpace,
                        rows: [
                          SettingsRow(
                            icon: Icons.home_work,
                            label:
                                '${activeSpace.name} · ${activeSpace.currency}',
                            onTap: () => context.push(AppRoutes.spaces),
                          ),
                        ],
                      ),

                    // About
                    SettingsSection(
                      title: l10n.aboutRukn,
                      rows: [
                        SettingsRow(
                          icon: Icons.info_outline,
                          label: l10n.aboutBrand,
                          value: l10n.aboutBody,
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        _kAppVersionLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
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

  Future<void> _replayIntro(BuildContext context, WidgetRef ref) async {
    await ref.read(walkthroughSeenProvider.notifier).reset();
    if (!context.mounted) return;
    context.go(AppRoutes.welcome);
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppDialog.confirm(
      context: context,
      title: l10n.signOutTitle,
      body: l10n.signOutBody,
      confirmLabel: l10n.signOut,
      cancelLabel: l10n.cancel,
      tone: ConfirmTone.destructive,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (e) {
      if (!context.mounted) return;
      AppToast.show(context, '$e', tone: ToastTone.error);
    }
  }
}

class _SyncPill extends StatelessWidget {
  const _SyncPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (
      Color background,
      Color foreground,
      IconData icon,
      String label,
    ) = count > 0
        ? (
            scheme.secondaryContainer,
            scheme.onSecondaryContainer,
            Icons.sync,
            l10n.syncQueued(count),
          )
        : (
            scheme.primaryContainer,
            scheme.onPrimaryContainer,
            Icons.check_circle,
            l10n.synced,
          );
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: foreground),
            ),
          ],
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}
