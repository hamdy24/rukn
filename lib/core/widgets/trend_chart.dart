import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../theme/app_theme.dart';

/// Price-trend chart (§G #20, B6 `Price Trend`): dashed grid, mono Y
/// labels, emerald polyline with white-ringed points, DM Sans date labels.
///
/// Contract:
/// * [values] are chronological (oldest → newest) unit prices; [labels]
///   carries one pre-formatted date string per value. Chart labels stay
///   Western/LTR in both locales (design pins the whole SVG `dir="ltr"` —
///   an axis is a data axis, see D-011).
/// * Always rendered inside a pinned [TextDirection.ltr], regardless of
///   the ambient direction (plan: "Charts must pin LTR").
/// * Responsive: fills its width; nothing is sized from the 390px canvas.
/// * Needs ≥ 2 points — callers render the single-purchase state instead.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.values,
    required this.labels,
    this.semanticLabel,
  });

  final List<double> values;
  final List<String> labels;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2 || values.length != labels.length) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: semanticLabel,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          // design `h-36` on a `w-full` SVG — fixed height, fluid width
          height: 144,
          width: double.infinity,
          child: CustomPaint(
            painter: _TrendPainter(
              values: values,
              labels: labels,
              yLabelStyle: AppTheme.monoMdOf(context)!.copyWith(
                fontSize: 10,
                height: 1.2,
                color: scheme.onSurfaceVariant,
              ),
              xLabelStyle: theme.textTheme.labelSmall!.copyWith(
                fontSize: 10,
                height: 1.2,
                color: scheme.onSurfaceVariant,
              ),
              xLastStyle: theme.textTheme.labelSmall!.copyWith(
                fontSize: 10,
                height: 1.2,
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
              gridColor: scheme.outline,
              lineColor: scheme.primary,
              dotFill: scheme.surfaceContainerLowest,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.values,
    required this.labels,
    required this.yLabelStyle,
    required this.xLabelStyle,
    required this.xLastStyle,
    required this.gridColor,
    required this.lineColor,
    required this.dotFill,
  });

  final List<double> values;
  final List<String> labels;
  final TextStyle yLabelStyle;
  final TextStyle xLabelStyle;
  final TextStyle xLastStyle;
  final Color gridColor;
  final Color lineColor;
  final Color dotFill;

  static final _yFormat = intl.NumberFormat('#,##0.##', 'en_US');

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Label gutter + plot box (design: labels end at x≈38, grid 38→304).
    final plotL = w > 160 ? 44.0 : w * 0.26;
    final plotR = w - 10;
    const plotT = 10.0;
    final plotB = h - 22; // X-axis date band

    // Axis: bottom = data min (design), top = min + 2·nice-step so the
    // range always covers the max while labels stay round numbers.
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final step = hi > lo
        ? _niceCeil((hi - lo) / 2)
        : _niceCeil(hi.abs() * 0.05);
    final axisLo = lo;
    final axisHi = lo + 2 * step;

    double yOf(double v) =>
        plotB - ((v - axisLo) / (axisHi - axisLo)) * (plotB - plotT);
    final n = values.length;
    double xOf(int i) => n == 1
        ? (plotL + plotR) / 2
        : plotL + 10 + (i / (n - 1)) * (plotR - plotL - 20);

    // Dashed grid + Y labels (lo / mid / hi).
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final v in [axisLo, axisLo + step, axisHi]) {
      final y = yOf(v);
      _dashed(canvas, Offset(plotL, y), Offset(plotR, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(text: _yFormat.format(v), style: yLabelStyle),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.end,
      )..layout(maxWidth: 38);
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // Trend line.
    final path = Path();
    for (var i = 0; i < n; i++) {
      final p = Offset(xOf(i), yOf(values[i]));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Points: white-ringed, newest filled (design `circle` r 4.5 / 5).
    for (var i = 0; i < n; i++) {
      final c = Offset(xOf(i), yOf(values[i]));
      if (i == n - 1) {
        canvas.drawCircle(c, 5, Paint()..color = lineColor);
      } else {
        canvas.drawCircle(c, 4.5, Paint()..color = dotFill);
        canvas.drawCircle(
          c,
          4.5,
          Paint()
            ..color = lineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }

    // X-axis dates: every point up to 6, then first/middle/last only.
    final shown = <int>{};
    if (n <= 6) {
      shown.addAll(List.generate(n, (i) => i));
    } else {
      shown
        ..add(0)
        ..add(n ~/ 2)
        ..add(n - 1);
    }
    for (final i in shown) {
      final style = i == n - 1 ? xLastStyle : xLabelStyle;
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: style),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 72);
      final cx = xOf(i);
      final left = (cx - tp.width / 2)
          .clamp(0.0, math.max(0.0, w - tp.width))
          .toDouble();
      tp.paint(canvas, Offset(left, h - tp.height));
    }
  }

  /// Smallest "round" step ≥ [x] from the 1/1.5/2/2.5/3/4/5/7.5 ladder
  /// (12.5 → 15, which reproduces the design's 160/175/190 axis exactly).
  static double _niceCeil(double x) {
    if (!(x > 0) || x.isInfinite || x.isNaN) return 1;
    final mag = math.pow(10, (math.log(x) / math.ln10).floor()).toDouble();
    for (final m in const [1, 1.5, 2, 2.5, 3, 4, 5, 7.5, 10]) {
      final v = mag * m;
      if (v >= x - 1e-9) return v;
    }
    return mag * 10;
  }

  static void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final delta = b - a;
    final total = delta.distance;
    if (total == 0) return;
    final dir = delta / total;
    var pos = 0.0;
    while (pos < total) {
      final end = math.min(pos + 3, total); // dasharray "3 3"
      canvas.drawLine(a + dir * pos, a + dir * end, paint);
      pos = end + 3;
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.values != values || old.labels != labels;
}
