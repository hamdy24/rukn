import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import 'walkthrough_providers.dart';

/// First-run walkthrough: tells the story of the app in four ruled pages,
/// anchored by the authored brand moment (ركن drawn in ink). Skippable,
/// replayable, seen-flag persisted — never forced twice.
class WalkthroughScreen extends ConsumerStatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  ConsumerState<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends ConsumerState<WalkthroughScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const _titles = [
    'Your home\u2019s corner',
    'The list writes itself',
    'The ledger never forgets',
    'Share the corner',
  ];
  static const _bodies = [
    'Rukn keeps what you have, what you need, and what it cost \u2014 one '
        'ledger both of you trust.',
    'Anything out of stock or running low lands on the shopping list by '
        'itself. No negotiating over chat.',
    'Every checkout records the real price you paid \u2014 totals build from '
        'what you actually paid.',
    'Send your invite code. Your partner joins and both of you shop from '
        'the same list. Free, forever.',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(walkthroughSeenProvider.notifier).markSeen();
    if (mounted) context.go('/');
  }

  void _next() {
    if (_index >= _titles.length - 1) {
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
    final last = _index == _titles.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _finish,
                child: const Text('Skip'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _BrandPage(word: 'ركن', title: _titles[0], body: _bodies[0]),
                  _DemoPage(
                    art: const _DeriveDemo(),
                    title: _titles[1],
                    body: _bodies[1],
                  ),
                  _DemoPage(
                    art: const _PriceLineDemo(),
                    title: _titles[2],
                    body: _bodies[2],
                  ),
                  _DemoPage(
                    art: const _InviteStamp(),
                    title: _titles[3],
                    body: _bodies[3],
                  ),
                ],
              ),
            ),
            // Mistara progress: four rules, the current one rubricated.
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _titles.length; i++)
                    GestureDetector(
                      // Progress rules double as direct page targets.
                      onTap: () => _pageController.jumpToPage(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        width: i == _index ? 26 : 16,
                        height: 3,
                        decoration: BoxDecoration(
                          color: i == _index
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(last ? 'Open my home' : 'Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandPage extends StatelessWidget {
  const _BrandPage(
      {required this.word, required this.title, required this.body});

  final String word;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const InkWordReveal(word: 'ركن', fontSize: 96),
          const SizedBox(height: 18),
          Text(
            'Rukn',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 30),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoPage extends StatelessWidget {
  const _DemoPage({required this.art, required this.title, required this.body});

  final Widget art;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          art,
          const SizedBox(height: 34),
          Text(title,
              textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 10),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Page 2: stock rows stagger in, then the OUT row derives itself onto the
/// shopping list below the rule.
class _DeriveDemo extends StatefulWidget {
  const _DeriveDemo();

  @override
  State<_DeriveDemo> createState() => _DeriveDemoState();
}

class _DeriveDemoState extends State<_DeriveDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _started = false;

  static const _rows = [
    ('Bread', 'IN', _stampIn),
    ('Milk', 'OUT', _stampOut),
    ('Detergent', 'LOW', _stampLow),
  ];
  static const _stampIn = 0;
  static const _stampOut = 1;
  static const _stampLow = 2;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _at(double begin, double end) => CurvedAnimation(
        parent: _c,
        curve: Interval(begin, end, curve: Curves.easeOutCubic),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(String name, String stamp, int kind, Animation<double> anim) {
      final color = switch (kind) {
        _stampIn => AppTheme.inStock,
        _stampLow => AppTheme.lowStock,
        _ => theme.colorScheme.primary,
      };
      return FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.25),
            end: Offset.zero,
          ).animate(anim),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(name, style: theme.textTheme.bodyLarge),
                ),
                StatusStamp(stamp, color: color, filled: kind == _stampOut),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeTransition(
          opacity: _at(0.0, 0.2),
          child: Text(
            'Inventory',
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: AppTheme.display,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(height: 1, color: theme.colorScheme.outline),
        for (var i = 0; i < _rows.length; i++)
          row(_rows[i].$1, _rows[i].$2, _rows[i].$3,
              _at(0.1 + i * 0.12, 0.4 + i * 0.12)),
        const SizedBox(height: 14),
        FadeTransition(
          opacity: _at(0.55, 0.7),
          child: Text(
            'Shopping \u2014 derived',
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: AppTheme.display,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        FadeTransition(
          opacity: _at(0.55, 0.7),
          child: Container(height: 1, color: theme.colorScheme.outline),
        ),
        FadeTransition(
          opacity: _at(0.65, 0.85),
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.4),
              end: Offset.zero,
            ).animate(_at(0.65, 0.85)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                      child: Text('Milk', style: theme.textTheme.bodyLarge)),
                  Icon(Icons.shopping_basket_outlined,
                      size: 18, color: theme.colorScheme.primary),
                ],
              ),
            ),
          ),
        ),
        FadeTransition(
          opacity: _at(0.85, 1.0),
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.4),
              end: Offset.zero,
            ).animate(_at(0.85, 1.0)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                      child:
                          Text('Detergent', style: theme.textTheme.bodyLarge)),
                  Icon(Icons.shopping_basket_outlined,
                      size: 18, color: theme.colorScheme.primary),
                ],
              ),
            ),
          ),
        ),
        Container(height: 1, color: theme.colorScheme.outline),
      ],
    );
  }
}

/// Page 3: a price timeline draws itself, then the month total rubricates.
class _PriceLineDemo extends StatefulWidget {
  const _PriceLineDemo();

  @override
  State<_PriceLineDemo> createState() => _PriceLineDemoState();
}

class _PriceLineDemoState extends State<_PriceLineDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final lineT = Curves.easeOutCubic
            .transform((_c.value / 0.7).clamp(0.0, 1.0));
        final totalT = Curves.easeOutCubic
            .transform(((_c.value - 0.7) / 0.3).clamp(0.0, 1.0));
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Milk \u2014 last 5 checkouts',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Y-endpoints at the left rule, vertically centred on them
                // (rules sit at 25% / 75% of the 96px chart).
                SizedBox(
                  width: 18,
                  height: 96,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 18,
                        child: Text(
                          '45',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 66,
                        child: Text(
                          '30',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 200,
                  height: 96,
                  child: CustomPaint(
                    painter: _MiniPricePainter(
                      progress: lineT,
                      rule: theme.colorScheme.outline,
                      accent: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(height: 1, color: theme.colorScheme.outline),
            const SizedBox(height: 10),
            Opacity(
              opacity: totalT,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('This month',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(width: 10),
                  Text(
                    'EGP 1,240',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MiniPricePainter extends CustomPainter {
  _MiniPricePainter({
    required this.progress,
    required this.rule,
    required this.accent,
  });

  final double progress;
  final Color rule;
  final Color accent;

  static const _pts = [
    (0.05, 0.75),
    (0.30, 0.35),
    (0.52, 0.55),
    (0.74, 0.25),
    (0.95, 0.45),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Baseline rules of the mini chart.
    final rulePaint = Paint()
      ..color = rule
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = h * i / 4;
      canvas.drawLine(Offset(0, y), Offset(w, y), rulePaint);
    }

    final path = Path()
      ..moveTo(_pts.first.$1 * w, _pts.first.$2 * h);
    for (final p in _pts.skip(1)) {
      path.lineTo(p.$1 * w, p.$2 * h);
    }
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final p in _pts) {
      final frac = p.$1;
      final appear = ((progress - frac) / 0.08).clamp(0.0, 1.0);
      if (appear <= 0) continue;
      canvas.drawCircle(
        Offset(p.$1 * w, p.$2 * h),
        3.5 * appear,
        Paint()..color = accent,
      );
    }
  }

  @override
  bool shouldRepaint(_MiniPricePainter old) =>
      old.progress != progress || old.rule != rule || old.accent != accent;
}

/// Page 4: the invite code as a stamp.
class _InviteStamp extends StatelessWidget {
  const _InviteStamp();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.gold, width: 1),
            borderRadius: BorderRadius.circular(6),
            color: theme.colorScheme.surfaceContainerLow,
          ),
          child: Column(
            children: [
              Text(
                'INVITE CODE',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A7K2M9',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_outline,
                size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              'Your partner joins with this code',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}
