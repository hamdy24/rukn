import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/ledger_art.dart';
import '../../l10n/generated/app_localizations.dart';
import 'walkthrough_providers.dart';

/// B2 "Walkthrough" — four ruled pages: brand header + Skip, the
/// design's static mock card per page, dot indicators, and a directional
/// Next / Get Started pill (FR: first-run intro, replayable).
///
/// Stage 4b restyle: layout and copy follow the Batch-2 designs (the
/// interim animated demos — ink reveal, derive/price/invite sketches —
/// are replaced by the design's mock cards). Logic is preserved:
/// seen-flag, skip, replay, and direct dot jumps.
class WalkthroughScreen extends ConsumerStatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  ConsumerState<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends ConsumerState<WalkthroughScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(walkthroughSeenProvider.notifier).markSeen();
    if (mounted) context.go(AppRoutes.home);
  }

  void _next() {
    if (_index >= 3) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final titles = [
      l10n.walk1Title,
      l10n.walk2Title,
      l10n.walk3Title,
      l10n.walk4Title,
    ];
    final bodies = [
      l10n.walk1Body,
      l10n.walk2Body,
      l10n.walk3Body,
      l10n.walk4Body,
    ];
    final last = _index == 3;
    // Forward arrow flips with direction (design AR shows `arrow_back`).
    final forward = Directionality.of(context) == TextDirection.ltr
        ? Icons.arrow_forward
        : Icons.arrow_back;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header: brand disc + wordmark | Skip.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                AppTheme.gutterXs,
                AppTheme.pageMargin,
                0,
              ),
              child: Row(
                children: [
                  const RuknBrandDisc(size: 36),
                  const SizedBox(width: AppTheme.gutterSm),
                  Text.rich(
                    TextSpan(
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTheme.displayOf(context),
                      ),
                      children: [
                        if (!isAr) const TextSpan(text: 'Rukn '),
                        TextSpan(
                          text: 'ركن',
                          style: TextStyle(
                            fontFamily: AppTheme.arabic,
                            color: isAr ? scheme.onSurface : scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.onSurfaceVariant,
                      textStyle: theme.textTheme.labelLarge,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusFull,
                        ),
                      ),
                    ),
                    child: Text(l10n.walkSkip),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _WalkPage(
                    mock: _WelcomeMock(l10n: l10n),
                    title: titles[0],
                    body: bodies[0],
                  ),
                  _WalkPage(
                    mock: _DeriveMock(l10n: l10n),
                    title: titles[1],
                    body: bodies[1],
                  ),
                  _WalkPage(
                    mock: _PriceMock(l10n: l10n),
                    title: titles[2],
                    body: bodies[2],
                  ),
                  _WalkPage(
                    mock: _InviteMock(l10n: l10n),
                    title: titles[3],
                    body: bodies[3],
                  ),
                ],
              ),
            ),
            // Footer: dot indicators (direct page targets) | Next /
            // Get Started pill.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                AppTheme.gutterMd,
                AppTheme.pageMargin,
                AppTheme.gutterLg,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Semantics(
                    container: true,
                    label: l10n.walkStep(_index + 1),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < titles.length; i++)
                          GestureDetector(
                            onTap: () => _pageController.jumpToPage(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppTheme.gutterSm / 2,
                              ),
                              width: i == _index ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _index
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusFull,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  PillButton(
                    last ? l10n.walkGetStarted : l10n.walkNext,
                    icon: last ? Icons.check : forward,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One page: the low-surface section card (mock + centered title/body),
/// vertically centered and scrollable when the viewport is short (D-012).
class _WalkPage extends StatelessWidget {
  const _WalkPage({
    required this.mock,
    required this.title,
    required this.body,
  });

  final Widget mock;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.gutterXl),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    mock,
                    const SizedBox(height: AppTheme.gutterLg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppTheme.gutterSm),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Page 1 mock: Shared Home card — badge + member count over the
/// Pantry / Market / Ledger tile grid.
class _WelcomeMock extends StatelessWidget {
  const _WelcomeMock({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(l10n.walkMockSharedHome),
              Text(l10n.walkMockMembers, style: theme.textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: AppTheme.gutterMd),
          Row(
            children: [
              _MockTile(
                icon: Icons.kitchen_outlined,
                iconColor: scheme.primary,
                label: l10n.walkMockPantry,
              ),
              const SizedBox(width: AppTheme.gutterSm),
              _MockTile(
                icon: Icons.shopping_bag_outlined,
                iconColor: scheme.secondary,
                label: l10n.walkMockMarket,
              ),
              const SizedBox(width: AppTheme.gutterSm),
              _MockTile(
                icon: Icons.receipt_long_outlined,
                iconColor: scheme.primary,
                label: l10n.walkMockLedger,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockTile extends StatelessWidget {
  const _MockTile({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.gutterMd),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: iconColor),
            const SizedBox(height: AppTheme.gutterXs),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Page 2 mock: two stock cards over the south arrow into the derived
/// (primary) Shopping List banner.
class _DeriveMock extends StatelessWidget {
  const _DeriveMock({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StockItemCard(
          title: l10n.walkMockMilk,
          subtitle: l10n.walkMockDairyPantry,
          badgeLabel: l10n.walkMockOutOfStock,
          badgeTone: BadgeTone.error,
        ),
        const SizedBox(height: AppTheme.gutterSm),
        _StockItemCard(
          title: l10n.walkMockOliveOil,
          subtitle: l10n.walkMockLowLeft,
          badgeLabel: l10n.walkMockLowStock,
          badgeTone: BadgeTone.warning,
        ),
        const SizedBox(height: AppTheme.gutterXs),
        Center(child: Icon(Icons.south, size: 22, color: scheme.primary)),
        const SizedBox(height: AppTheme.gutterXs),
        Container(
          padding: const EdgeInsets.all(AppTheme.gutterMd),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppTheme.shadowSm,
          ),
          child: Row(
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 20,
                color: scheme.onPrimary,
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: Text(
                  l10n.walkMockListReady,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              StatusBadge(l10n.walkMockAuto),
            ],
          ),
        ),
      ],
    );
  }
}

class _StockItemCard extends StatelessWidget {
  const _StockItemCard({
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.badgeTone,
  });

  final String title;
  final String subtitle;
  final String badgeLabel;
  final BadgeTone badgeTone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          StatusBadge(badgeLabel, tone: badgeTone),
        ],
      ),
    );
  }
}

/// Page 3 mock: last checkout over the Oct/Nov/Dec price strip (Dec
/// highlighted). Figures are static illustration copy — Western digits,
/// mono, LTR-pinned in both locales (D-011).
class _PriceMock extends StatelessWidget {
  const _PriceMock({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final months = [
      intl.DateFormat.MMM(locale.toString()).format(DateTime(2026, 10)),
      intl.DateFormat.MMM(locale.toString()).format(DateTime(2026, 11)),
      intl.DateFormat.MMM(locale.toString()).format(DateTime(2026, 12)),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.walkMockOliveOil,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      l10n.walkMockPaid,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              // Money stays LTR-pinned with tabular figures in both locales.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '185.00 EGP',
                  style: AppTheme.monoMdOf(
                    context,
                  )?.copyWith(color: scheme.primary),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.only(top: AppTheme.gutterMd),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                _MonthCell(month: months[0], value: '168'),
                const SizedBox(width: AppTheme.gutterSm),
                _MonthCell(month: months[1], value: '175'),
                const SizedBox(width: AppTheme.gutterSm),
                _MonthCell(month: months[2], value: '185', active: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    required this.month,
    required this.value,
    this.active = false,
  });

  final String month;
  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.gutterSm),
        decoration: BoxDecoration(
          color: active ? scheme.primaryContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: Column(
          children: [
            Text(
              month,
              style: theme.textTheme.bodySmall?.copyWith(
                color: active
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: AppTheme.tabular(AppTheme.monoMdOf(context)).copyWith(
                color: active ? scheme.onPrimaryContainer : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page 4 mock: household Space card — identity + Equal Access badge
/// over the member avatars and invite row.
class _InviteMock extends StatelessWidget {
  const _InviteMock({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.walkMockSpaceName,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      l10n.walkMockSpaceLine,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              StatusBadge(l10n.walkMockEqual),
            ],
          ),
          Container(
            padding: const EdgeInsets.only(top: AppTheme.gutterMd),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MemberAvatar(
                      letter: 'O',
                      background: scheme.primary,
                      foreground: scheme.onPrimary,
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    _MemberAvatar(
                      letter: 'L',
                      background: scheme.secondary,
                      foreground: scheme.onSecondary,
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    _MemberAvatar(
                      letter: 'N',
                      background: scheme.primaryContainer,
                      foreground: scheme.onPrimaryContainer,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  l10n.walkMockInvite,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({
    required this.letter,
    required this.background,
    required this.foreground,
  });

  final String letter;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
