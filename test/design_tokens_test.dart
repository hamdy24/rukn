import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rukn/core/l10n/locale_codes.dart';
import 'package:rukn/core/theme/app_theme.dart';
import 'package:rukn/core/utils/currency.dart';
import 'package:rukn/core/utils/formatter.dart';

/// Stage 8 cross-cutting audit: the Official Design System token values
/// byte-verified in `DECISIONS.md` (D-010) must survive in `AppTheme`, key
/// foreground/background pairs must clear WCAG AA, and the digit rule must
/// hold in both locales (D-011 / D-015).
double _linear(double v) =>
    v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

// Flutter 3.44 exposes Color channels as 0..1 doubles.
double _luminance(Color color) =>
    0.2126 * _linear(color.r) +
    0.7152 * _linear(color.g) +
    0.0722 * _linear(color.b);

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en_US');
  });

  group('Official DS tokens', () {
    test('light + dark primaries and ground match the manifest', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();
      expect(light.colorScheme.primary, const Color(0xFF1A6B51));
      expect(light.colorScheme.onPrimary, const Color(0xFFFFFFFF));
      expect(light.colorScheme.surface, const Color(0xFFFCF9F3));
      expect(light.colorScheme.primaryContainer, const Color(0xFFA6F2D1));
      expect(dark.colorScheme.primary, const Color(0xFF8AD6B6));
      expect(dark.colorScheme.surface, const Color(0xFF131410));
      expect(dark.colorScheme.surfaceContainerLowest, const Color(0xFF0E0E0B));
    });

    test('radius, spacing and motion scales are the design tokens', () {
      expect(AppTheme.radiusSm, 8);
      expect(AppTheme.radiusMd, 16);
      expect(AppTheme.radiusLg, 24);
      expect(AppTheme.pageMargin, 16);
      expect(AppTheme.gutterMd, 12);
      expect(AppTheme.stateChange, const Duration(milliseconds: 160));
      expect(AppTheme.surfaceEnter, const Duration(milliseconds: 260));
      expect(AppTheme.easeStandard, const Cubic(0.22, 1, 0.36, 1));
    });
  });

  group('contrast (WCAG AA)', () {
    test('core text/container pairs clear 4.5:1', () {
      final light = AppTheme.light().colorScheme;
      final dark = AppTheme.dark().colorScheme;
      final pairs = <(Color, Color)>[
        (light.onSurface, light.surface),
        (light.onSurfaceVariant, light.surfaceContainerLow),
        (light.onPrimary, light.primary),
        (light.onPrimaryContainer, light.primaryContainer),
        (light.onSecondaryContainer, light.secondaryContainer),
        (light.onErrorContainer, light.errorContainer),
        (dark.onSurface, dark.surface),
        (dark.onSurfaceVariant, dark.surfaceContainerLow),
        (dark.onPrimary, dark.primary),
        (dark.onPrimaryContainer, dark.primaryContainer),
      ];
      for (final (fg, bg) in pairs) {
        expect(
          _contrast(fg, bg),
          greaterThanOrEqualTo(4.5),
          reason: '$fg on $bg',
        );
      }
    });
  });

  group('digit rule', () {
    test('money uses Western digits + explicit code in both locales', () {
      for (final locale in [const Locale(kLocaleEn), const Locale(kLocaleAr)]) {
        expect(formatMoney(1485, kCurrencyEgp, locale), '1,485.00 EGP');
      }
      expect(formatMoneyDigits(185), '185.00');
      expect(formatQuantity(2), '2');
      expect(formatQuantity(1.5), '1.5');
    });

    test('AR same-year month range matches the design (no year)', () {
      final ar = formatMonthRange(
        DateTime(2026, 9, 1),
        DateTime(2026, 12, 1),
        const Locale(kLocaleAr),
      );
      expect(ar, isNot(contains('2026')));
      expect(ar, contains('–'));
      final en = formatMonthRange(
        DateTime(2026, 9, 1),
        DateTime(2026, 12, 1),
        const Locale(kLocaleEn),
      );
      expect(en, contains('2026'));
    });
  });
}
