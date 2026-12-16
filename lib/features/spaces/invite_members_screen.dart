import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/routing/app_nav.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/icon_disc.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import 'space_model.dart';
import 'spaces_providers.dart';
import 'spaces_screen.dart';

/// B3 "Invite Members" (FR-SPC-03): QR disc + how-it-works copy + the
/// selectable 6-character invitation code, Copy Code, and Share
/// Invitation — `share_plus` hands the invite text to the OS share sheet
/// (dependency approved by hamdy this session).
class InviteMembersScreen extends ConsumerWidget {
  const InviteMembersScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.value ?? const <Space>[];
    Space? space;
    for (final s in spaces) {
      if (s.id == spaceId) {
        space = s;
        break;
      }
    }
    final resolved = space;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            spacesCenteredHeader(context, l10n.inviteMembers),
            Expanded(
              child: spacesAsync.hasValue && resolved == null
                  ? EmptyLedger(
                      art: const CornerArt(),
                      title: l10n.spaceNotFoundTitle,
                      body: l10n.spaceNotFoundBody,
                      action: PillButton(
                        l10n.navHome,
                        variant: PillButtonVariant.tertiary,
                        onPressed: () => AppNav.go(context, AppRoutes.home),
                      ),
                    )
                  : resolved == null
                  ? const SkeletonPage(
                      cards: [
                        SkeletonCard(
                          padding: EdgeInsets.all(AppTheme.gutterXl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SkeletonCircle(),
                              SizedBox(height: AppTheme.gutterLg),
                              SkeletonBar(widthFactor: 0.6, height: 16),
                            ],
                          ),
                        ),
                      ],
                    )
                  : _invite(context, l10n, theme, scheme, resolved),
            ),
          ],
        ),
      ),
    );
  }

  Widget _invite(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme scheme,
    Space space,
  ) {
    final code = space.inviteCode;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTheme.gutterXl),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.shadowSm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: IconDisc(Icons.qr_code_2, size: 56)),
              const SizedBox(height: AppTheme.gutterLg),
              Text(
                space.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: AppTheme.gutterSm),
              Text.rich(
                TextSpan(
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  children: [
                    TextSpan(text: l10n.inviteBodyBefore),
                    TextSpan(
                      text: l10n.joinSpace,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    TextSpan(text: l10n.inviteBodyAfter),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.gutterLg),
              if (code == null || code.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppTheme.gutterLg),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.noInviteCodeTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppTheme.gutterXs),
                      Text(
                        l10n.noInviteCodeBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.gutterMd,
                    vertical: AppTheme.gutterLg,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.invitationCode.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppTheme.gutterXs),
                      SelectableText(
                        code.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: AppTheme.monoMdOf(context)?.copyWith(
                          fontSize: 28,
                          letterSpacing: 6,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.gutterLg),
                SizedBox(
                  height: 48,
                  child: PillButton(
                    l10n.copyCode,
                    icon: Icons.copy,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: code));
                      if (!context.mounted) return;
                      AppToast.show(
                        context,
                        l10n.codeCopied,
                        tone: ToastTone.success,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppTheme.gutterSm),
                SizedBox(
                  height: 48,
                  child: PillButton(
                    l10n.shareInvitation,
                    variant: PillButtonVariant.secondary,
                    icon: Icons.share,
                    onPressed: () async {
                      try {
                        await SharePlus.instance.share(
                          ShareParams(
                            text: l10n.shareInviteText(
                              space.name,
                              code.toUpperCase(),
                            ),
                          ),
                        );
                      } catch (_) {
                        if (!context.mounted) return;
                        // Present a clean message, not the raw exception
                        // (the app-wide error handler lands later).
                        AppToast.show(
                          context,
                          l10n.actionFailed,
                          tone: ToastTone.error,
                        );
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
