import 'package:flutter/material.dart';

/// Tonal circle behind a hero or card icon: [size] px disc, [size] / 2 px
/// glyph, `primaryContainer` on `onPrimaryContainer` unless the caller
/// passes its own pair (PR #1 review — the disc geometry lives here once).
class IconDisc extends StatelessWidget {
  const IconDisc(
    this.icon, {
    super.key,
    this.size = 64,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: size / 2,
        color: foreground ?? scheme.onPrimaryContainer,
      ),
    );
  }
}
