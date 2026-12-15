import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';

/// Shared B8 chrome: left-aligned headline header (back circle + title +
/// body-sm subtitle), matching `batch8_settings_light.html`.
Widget settingsHeader(
  BuildContext context, {
  required String title,
  required String subtitle,
  String fallbackPath = AppRoutes.settings,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  return Padding(
    padding: const EdgeInsets.fromLTRB(
      AppTheme.pageMargin,
      AppTheme.gutterLg,
      AppTheme.pageMargin,
      0,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PillIconButton(
          icon: Icons.arrow_back,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(fallbackPath),
        ),
        const SizedBox(width: AppTheme.gutterSm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontFamily: AppTheme.displayOf(context),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// B8 section: `label-lg` caption over a `rounded-lg` card whose rows are
/// separated by hairlines (`mx-gutter-md` in the design).
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppTheme.gutterSm,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            // design `rounded-lg` = 24 = AppTheme.radiusMd.
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppTheme.shadowSm,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: AppTheme.gutterMd,
                    endIndent: AppTheme.gutterMd,
                    color: theme.colorScheme.outlineVariant,
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One 48px-min tappable settings row: leading icon, label, optional value
/// trailing, and a chevron (LTR/RTL-aware).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.destructive = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final foreground = destructive ? scheme.error : scheme.onSurface;
    final style = theme.textTheme.bodyLarge?.copyWith(color: foreground);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.gutterMd,
            vertical: 12,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: destructive ? scheme.error : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: style)),
              if (value != null) ...[
                const SizedBox(width: AppTheme.gutterSm),
                Text(
                  value!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: AppTheme.gutterSm),
                trailing!,
              ],
              if (onTap != null) ...[
                const SizedBox(width: 6),
                Icon(
                  rtl ? Icons.chevron_left : Icons.chevron_right,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet information card (`rounded-md`, surface-container-low) used under
/// Settings/Profile for explanatory copy.
class SettingsNote extends StatelessWidget {
  const SettingsNote({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // design `rounded-md`
      ),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        child: child,
      ),
    );
  }
}

/// Design feedback banner (primary-container / error-container, radius 12).
enum SettingsBannerTone { success, error }

class SettingsBanner extends StatelessWidget {
  const SettingsBanner({super.key, required this.tone, required this.message});

  final SettingsBannerTone tone;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color background, Color foreground, IconData icon) = switch (tone) {
      SettingsBannerTone.success => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.check_circle,
      ),
      SettingsBannerTone.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: background,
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

/// Arabic-friendly initials for the profile disc (first character of each
/// name word); falls back to a person glyph when there is no name.
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0];
  return '${parts.first[0]}${parts.last[0]}';
}
