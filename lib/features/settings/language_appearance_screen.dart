import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/locale_codes.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import 'settings_widgets.dart';

/// B8 Language & Appearance — the design shows EN/AR + Light/Dark cards;
/// the approved plan adds the 3-way theme picker (Light/Dark/System) over
/// the existing persisted [themeModeProvider]. Language uses the existing
/// persisted [localeProvider] (full NFR-02 RTL support).
class LanguageAppearanceScreen extends ConsumerWidget {
  const LanguageAppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;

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
                title: l10n.languageAppearance,
                subtitle: l10n.personalPrefs,
                fallbackPath: AppRoutes.settings,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppTheme.gutterMd,
                  children: [
                    Text(
                      l10n.language,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTheme.displayOf(context),
                      ),
                    ),
                    _ChoiceCard(
                      title: l10n.langNameEnglish,
                      body: l10n.langEnglishBody,
                      selected: locale != kLocaleAr,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(const Locale(kLocaleEn)),
                    ),
                    _ChoiceCard(
                      title: l10n.langNameArabic,
                      body: l10n.langArabicBody,
                      selected: locale == kLocaleAr,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(const Locale(kLocaleAr)),
                    ),
                    const SizedBox(height: AppTheme.gutterXs),
                    Text(
                      l10n.appearance,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTheme.displayOf(context),
                      ),
                    ),
                    _ChoiceCard(
                      icon: Icons.light_mode,
                      title: l10n.themeLight,
                      body: l10n.themeLightBody,
                      selected: mode == ThemeMode.light,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .set(ThemeMode.light),
                    ),
                    _ChoiceCard(
                      icon: Icons.dark_mode,
                      title: l10n.themeDark,
                      body: l10n.themeDarkBody,
                      selected: mode == ThemeMode.dark,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .set(ThemeMode.dark),
                    ),
                    _ChoiceCard(
                      icon: Icons.brightness_auto,
                      title: l10n.themeSystem,
                      body: l10n.themeSystemBody,
                      selected: mode == ThemeMode.system,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .set(ThemeMode.system),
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

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final IconData? icon;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusMd);
    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? scheme.primary : Colors.transparent,
          width: selected ? 2 : 0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.all(AppTheme.gutterMd),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 22,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppTheme.gutterSm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Icon(
                selected ? Icons.check_circle : Icons.chevron_right,
                size: 22,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
