import 'package:flutter/material.dart';

import '../l10n/locale_codes.dart';
import '../theme/app_theme.dart';

/// Linework illustrations for the ruled-board world — hand-drawn pantry
/// scenes in ink hairlines, never emoji or stock glyphs.
/// Every art widget paints from the theme so light/dark both hold.

class ShelfArt extends StatelessWidget {
  const ShelfArt({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      width: 172,
      height: 120,
      child: CustomPaint(
        painter: _ShelfPainter(
          ink: t.colorScheme.onSurface,
          rule: t.colorScheme.outline,
          accent: t.colorScheme.primary,
        ),
      ),
    );
  }
}

class BasketArt extends StatelessWidget {
  const BasketArt({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      width: 172,
      height: 120,
      child: CustomPaint(
        painter: _BasketPainter(
          ink: t.colorScheme.onSurface,
          rule: t.colorScheme.outline,
          accent: t.colorScheme.primary,
        ),
      ),
    );
  }
}

class ReceiptArt extends StatelessWidget {
  const ReceiptArt({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      width: 172,
      height: 120,
      child: CustomPaint(
        painter: _ReceiptPainter(
          ink: t.colorScheme.onSurface,
          rule: t.colorScheme.outline,
          accent: t.colorScheme.primary,
        ),
      ),
    );
  }
}

class CornerArt extends StatelessWidget {
  const CornerArt({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      width: 172,
      height: 110,
      child: CustomPaint(
        painter: _CornerPainter(
          ink: t.colorScheme.onSurface,
          accent: t.colorScheme.primary,
        ),
      ),
    );
  }
}

class _ShelfPainter extends CustomPainter {
  _ShelfPainter({required this.ink, required this.rule, required this.accent});
  final Color ink;
  final Color rule;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final inkPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final rulePaint = Paint()
      ..color = rule
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final w = size.width;
    // Two shelf rules.
    final shelfY = size.height * 0.72;
    final lowerY = size.height * 0.97;
    canvas.drawLine(Offset(4, shelfY), Offset(w - 4, shelfY), inkPaint);
    canvas.drawLine(Offset(4, lowerY), Offset(w - 4, lowerY), rulePaint);

    // Bottle (left).
    final bottle = Path()
      ..moveTo(22, shelfY)
      ..lineTo(22, shelfY - 44)
      ..lineTo(30, shelfY - 54)
      ..lineTo(38, shelfY - 54)
      ..lineTo(46, shelfY - 44)
      ..lineTo(46, shelfY)
      ..close();
    canvas.drawPath(bottle, inkPaint);
    canvas.drawLine(
      Offset(22, shelfY - 30),
      Offset(46, shelfY - 30),
      rulePaint,
    );

    // Jar (middle).
    final jar = RRect.fromRectAndRadius(
      Rect.fromLTWH(66, shelfY - 40, 44, 40),
      const Radius.circular(6),
    );
    canvas.drawRRect(jar, inkPaint);
    canvas.drawLine(
      Offset(70, shelfY - 32),
      Offset(106, shelfY - 32),
      rulePaint,
    );

    // Box (right) — empty placeholder outline in accent, dashed: the gap
    // the user will fill.
    final box = Path()
      ..moveTo(126, shelfY)
      ..lineTo(126, shelfY - 34)
      ..lineTo(158, shelfY - 34)
      ..lineTo(158, shelfY)
      ..close();
    final dashPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    _drawDashed(canvas, box, dashPaint);
  }

  static void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 6,
    double gap = 5,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_ShelfPainter old) =>
      old.ink != ink || old.rule != rule || old.accent != accent;
}

class _BasketPainter extends CustomPainter {
  _BasketPainter({required this.ink, required this.rule, required this.accent});
  final Color ink;
  final Color rule;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final inkPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final rulePaint = Paint()
      ..color = rule
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final w = size.width;
    final rimY = size.height * 0.42;
    final bottomY = size.height * 0.94;

    // Handle.
    final handle = Path()
      ..moveTo(w * 0.30, rimY)
      ..quadraticBezierTo(w * 0.5, rimY - w * 0.30, w * 0.70, rimY);
    canvas.drawPath(handle, inkPaint);

    // Body (trapezoid).
    final body = Path()
      ..moveTo(w * 0.13, rimY)
      ..lineTo(w * 0.87, rimY)
      ..lineTo(w * 0.74, bottomY)
      ..lineTo(w * 0.26, bottomY)
      ..close();
    canvas.drawPath(body, inkPaint);

    // Weave.
    canvas.drawLine(
      Offset(w * 0.42, rimY + 4),
      Offset(w * 0.38, bottomY - 4),
      rulePaint,
    );
    canvas.drawLine(
      Offset(w * 0.58, rimY + 4),
      Offset(w * 0.62, bottomY - 4),
      rulePaint,
    );
    canvas.drawLine(
      Offset(w * 0.18, rimY + 18),
      Offset(w * 0.82, rimY + 18),
      rulePaint,
    );

    // A rubric price tag resting in the basket.
    final tag = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.44, rimY + 8, w * 0.16, 14),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      tag,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_BasketPainter old) =>
      old.ink != ink || old.rule != rule || old.accent != accent;
}

class _ReceiptPainter extends CustomPainter {
  _ReceiptPainter({
    required this.ink,
    required this.rule,
    required this.accent,
  });
  final Color ink;
  final Color rule;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final left = w * 0.24;
    final right = w * 0.76;
    final top = h * 0.08;
    final bottom = h * 0.90;

    // Receipt outline with zigzag torn bottom.
    final outline = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(right, bottom);
    const teeth = 5;
    final toothW = (right - left) / teeth;
    for (var i = 0; i < teeth; i++) {
      final x2 = right - toothW * (i + 1);
      outline
        ..lineTo(x2 + toothW / 2, bottom + 8)
        ..lineTo(x2, bottom);
    }
    outline
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(
      outline,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );

    // Header rule + two ledger lines.
    final rulePaint = Paint()
      ..color = rule
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawLine(
      Offset(left + 8, top + 12),
      Offset(right - 8, top + 12),
      rulePaint,
    );
    canvas.drawLine(
      Offset(left + 8, top + 24),
      Offset(right - 30, top + 24),
      rulePaint,
    );

    // Rubric price line (the timeline the ledger keeps).
    final pts = <Offset>[
      Offset(left + 10, bottom - 18),
      Offset(left + (right - left) * 0.38, bottom - 34),
      Offset(left + (right - left) * 0.62, bottom - 26),
      Offset(right - 12, bottom - 46),
    ];
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      line.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    for (final p in pts) {
      canvas.drawCircle(
        p,
        2.6,
        Paint()
          ..color = accent
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(_ReceiptPainter old) =>
      old.ink != ink || old.rule != rule || old.accent != accent;
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.ink, required this.accent});
  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    // Two meeting rules = a corner (ركن) of the mistara board.
    final inkPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.18, size.height * 0.2),
      Offset(size.width * 0.18, size.height * 0.82),
      inkPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.18, size.height * 0.82),
      Offset(size.width * 0.86, size.height * 0.82),
      inkPaint,
    );
    // Rubric flourish inside the corner.
    final swash = Path()
      ..moveTo(size.width * 0.30, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.38,
        size.width * 0.74,
        size.height * 0.58,
      );
    canvas.drawPath(
      swash,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CornerPainter old) =>
      old.ink != ink || old.accent != accent;
}

/// The authored brand moment: the word ركن revealed under a moving reed-pen
/// nib with a tapered ink swash drawn beneath it. Respects Reduce Motion by
/// jumping to the finished state.
class InkWordReveal extends StatefulWidget {
  const InkWordReveal({
    super.key,
    this.word = 'ركن',
    this.fontSize = 92,
    this.duration = const Duration(milliseconds: 1500),
    this.autoplay = true,
  });

  final String word;
  final double fontSize;
  final Duration duration;
  final bool autoplay;

  @override
  State<InkWordReveal> createState() => InkWordRevealState();
}

class InkWordRevealState extends State<InkWordReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce || !widget.autoplay) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nibColor = theme.colorScheme.onSurface;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                // Natural width of the word at this font size.
                final tp = TextPainter(
                  text: TextSpan(
                    text: widget.word,
                    style: TextStyle(
                      // The reveal word is the Arabic brand mark — always Cairo.
                      fontFamily: AppTheme.arabic,
                      fontSize: widget.fontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  textDirection: TextDirection.ltr,
                )..layout();
                final wordWidth = tp.width;
                final clipWidth = wordWidth * t;
                return SizedBox(
                  width: wordWidth,
                  height: widget.fontSize * 1.15,
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      // Reveal from the right (Arabic reads right-to-left).
                      Positioned(
                        right: 0,
                        top: 0,
                        width: clipWidth,
                        height: widget.fontSize * 1.15,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            widget.word,
                            textDirection: TextDirection.rtl,
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontSize: widget.fontSize,
                              height: 1.0,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      // Reed-pen nib riding the reveal edge.
                      if (t > 0.02 && t < 0.985)
                        Positioned(
                          right: clipWidth - 3,
                          top: widget.fontSize * 0.5,
                          child: Transform.rotate(
                            angle: 0.35,
                            child: Container(
                              width: 5,
                              height: widget.fontSize * 0.42,
                              decoration: BoxDecoration(
                                color: nibColor,
                                borderRadius: BorderRadius.circular(2.5),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            // Tapered swash under the word, drawn with the reveal.
            CustomPaint(
              size: Size(200, 16),
              painter: _SwashPainter(
                progress: t,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SwashPainter extends CustomPainter {
  _SwashPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(6, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.1,
        size.width * 0.6,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 1.0,
        size.width - 6,
        size.height * 0.35,
      );
    // Taper: sample along the path and stamp circles of varying radius.
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final len = metric.length * progress;
    const steps = 90;
    for (var i = 0; i <= steps; i++) {
      final d = len * (i / steps);
      if (d <= 0) continue;
      final pos = metric.getTangentForOffset(d);
      if (pos == null) continue;
      final frac = i / steps;
      final r = 1.0 + 2.2 * (1 - (2 * frac - 1).abs());
      canvas.drawCircle(pos.position, r, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_SwashPainter old) =>
      old.progress != progress || old.color != color;
}

/// The Rukn mark (rounded square + arc) painted from the logo SVG so no
/// untracked asset file is needed; strokes follow the theme container
/// tokens (mint/peach in light, dark equivalents in dark mode).
class RuknMarkPainter extends CustomPainter {
  const RuknMarkPainter({required this.square, required this.arc});

  final Color square;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    // Logo viewBox is 32; the design renders it at half the disc's side
    // (20px in the 40px avatar, 18px in the 36px header disc) — one scale
    // (strokes included), centered.
    final side = size.width < size.height ? size.width : size.height;
    final rendered = side * 0.5;
    canvas.translate((size.width - rendered) / 2, (size.height - rendered) / 2);
    canvas.scale(rendered / 32);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 5, 22, 22),
        const Radius.circular(8.5),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = square,
    );

    final arcPath = Path()
      ..moveTo(12, 20)
      ..cubicTo(12, 15.5817, 15.5817, 12, 20, 12);
    canvas.drawPath(
      arcPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = arc,
    );
  }

  @override
  bool shouldRepaint(RuknMarkPainter old) =>
      old.square != square || old.arc != arc;
}

/// Brand disc: primary circle + [RuknMarkPainter] — Home's space avatar
/// (40px) and the B2 walkthrough header (36px).
class RuknBrandDisc extends StatelessWidget {
  const RuknBrandDisc({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
      child: CustomPaint(
        painter: RuknMarkPainter(
          square: scheme.primaryContainer,
          arc: scheme.secondaryContainer,
        ),
      ),
    );
  }
}

/// "Rukn ركن" wordmark (design `title-md`): the Latin lead in the display
/// face + the Arabic mark in primary (on-surface when the UI itself is
/// Arabic). Shared by the walkthrough and B2 auth headers.
class RuknWordmark extends StatelessWidget {
  const RuknWordmark({super.key, this.style});

  /// Defaults to `title-md` in the locale's display face.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isAr = Localizations.localeOf(context).languageCode == kLocaleAr;
    return Text.rich(
      TextSpan(
        style:
            style ??
            theme.textTheme.titleMedium?.copyWith(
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
    );
  }
}
