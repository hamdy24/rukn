import 'package:flutter/material.dart';

import '../l10n/locale_codes.dart';
import '../theme/app_theme.dart';

/// Linework illustrations for the ruled-board world — hand-drawn pantry
/// scenes in ink hairlines, never emoji or stock glyphs.
/// Every art widget paints from the theme so light/dark both hold.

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
