import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/locale_codes.dart';

/// Central formatting utility (PR #1 review): every money, date and
/// quantity string the app renders comes from here, so the design's digit
/// and layout rules (D-010 / D-011 / D-015) live in one core place.

/// Formats [amount] for [currencyCode] (NFR-02, D-011 + D-015).
///
/// designMd money rule (D-010 SoT): Western digits (`0-9`) in **both**
/// locales, number-first layout `<number> <CODE>` with the explicit
/// currency code (`EGP` / `SAR` / `USD`), locale-independent `#,##0.00`
/// grouping so AR renders `1,485.00 EGP` exactly like the designs.
/// Callers add tabular figures via `AppTheme.tabular` where the design
/// pins `tabular-nums`.
///
/// [locale] is kept for API stability (all money call sites pass it);
/// digit shaping no longer follows it — superseded by designMd per D-011.
String formatMoney(num amount, String currencyCode, Locale locale) {
  final digits = NumberFormat('#,##0.00', 'en_US').format(amount);
  return '$digits $currencyCode';
}

/// Western `#,##0.00` digits **without** the currency code, for the
/// fields where the design omits it (record unit price `185.00 / L`,
/// chart strip `160.00`).
String formatMoneyDigits(num amount) =>
    NumberFormat('#,##0.00', 'en_US').format(amount);

/// `Dec 5, 2026` / `٥ ديسمبر ٢٠٢٦` — locale date (yMMMd).
String formatDate(DateTime dateTime, Locale locale) =>
    DateFormat.yMMMd(locale.toString()).format(dateTime.toLocal());

/// Chart axis label `Sep 12` — pinned `en_US` like the design's LTR SVG
/// (the chart interior stays Western in both locales).
String formatMonthDay(DateTime dateTime) =>
    DateFormat.MMMd('en_US').format(dateTime.toLocal());

/// Card range label: EN `Sep – Dec 2026`, or `Dec 2025 – Feb 2026` when
/// the ends fall in different years (design: `Sep – Dec 2026`). The AR
/// design omits the year for a same-year range (`سبتمبر – ديسمبر`) — Stage 8
/// copy pass follows the design; cross-year ranges keep both years.
String formatMonthRange(DateTime first, DateTime last, Locale locale) {
  final localeTag = locale.toString();
  final firstMonth = DateFormat.MMM(localeTag).format(first.toLocal());
  final lastMonth = DateFormat.MMM(localeTag).format(last.toLocal());
  if (first.year == last.year) {
    return locale.languageCode == kLocaleAr
        ? '$firstMonth – $lastMonth'
        : '$firstMonth – $lastMonth '
              '${DateFormat.y(localeTag).format(last.toLocal())}';
  }
  return '$firstMonth ${DateFormat.y(localeTag).format(first.toLocal())} – '
      '$lastMonth ${DateFormat.y(localeTag).format(last.toLocal())}';
}

/// Quantity without trailing-zero noise: `2`, `1.5` (never `2.0`).
String formatQuantity(num quantity) => quantity == quantity.roundToDouble()
    ? quantity.toInt().toString()
    : '$quantity';
