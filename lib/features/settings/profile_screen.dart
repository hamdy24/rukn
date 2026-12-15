import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import 'settings_widgets.dart';

/// B8 Profile Overview: identity card + supported account details + the
/// Household Spaces pointer. Profile photo upload is "Planned" in the
/// design (no capability), and email is identifier-only.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(currentUserProvider);

    final displayName = (user?.userMetadata?['display_name'] as String?)
        ?.trim();
    final name = (displayName == null || displayName.isEmpty)
        ? (user?.email ?? l10n.appTitle)
        : displayName;
    final email = user?.email ?? l10n.emailPassword;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppTheme.gutterLg,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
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
                          : context.go(AppRoutes.settings),
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: PillButton(
                          l10n.editProfile,
                          icon: Icons.edit,
                          onPressed: () =>
                              context.push(AppRoutes.settingsProfileEdit),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppTheme.gutterLg,
                  children: [
                    // Identity card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.gutterXl),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        boxShadow: AppTheme.shadowSm,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initialsOf(name),
                              style: theme.textTheme.headlineLarge?.copyWith(
                                color: scheme.onPrimary,
                                fontFamily: AppTheme.displayOf(context),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppTheme.gutterSm),
                          Text(
                            name,
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontFamily: AppTheme.displayOf(context),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppTheme.gutterSm),
                          _PlannedPhotoChip(text: l10n.profilePhotoPlanned),
                        ],
                      ),
                    ),
                    SettingsSection(
                      title: l10n.accountDetails,
                      rows: [
                        _Detail(label: l10n.displayName, value: name),
                        _Detail(label: l10n.authEmailLabel, value: email),
                        _Detail(
                          label: l10n.signInMethod,
                          value: l10n.emailPassword,
                        ),
                      ],
                    ),
                    SettingsNote(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.householdSpaces,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(l10n.spaceNamesBody),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppTheme.gutterSm),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.spaces),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.gutterSm,
                              ),
                              minimumSize: const Size(0, 36),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n.openSpaces,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                              ),
                            ),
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
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.gutterMd,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlannedPhotoChip extends StatelessWidget {
  const _PlannedPhotoChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_camera, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
