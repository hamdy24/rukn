import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Date/quantity helpers shared by the three B6 surfaces.
///
/// Money itself always goes through `formatMoney` (D-015); these cover
/// the non-money numerals the designs pin to Western digits (D-011: qty
/// stays `2 L` in AR too — `الكمية 2 L`), while *dates* follow the
/// locale (AR design: `٥ ديسمبر ٢٠٢٦`).

/// `Dec 5, 2026` / `٥ ديسمبر ٢٠٢٦` — locale date (yMMMd).
String historyDate(DateTime dt, Locale locale) =>
    DateFormat.yMMMd(locale.toString()).format(dt.toLocal());

/// Chart axis label `Sep 12` — pinned `en_US` like the design's LTR SVG
/// (the chart interior stays Western in both locales).
String historyChartDate(DateTime dt) =>
    DateFormat.MMMd('en_US').format(dt.toLocal());

/// Card range label: EN `Sep – Dec 2026`, or `Dec 2025 – Feb 2026` when
/// the ends fall in different years (design: `Sep – Dec 2026`). The AR
/// design omits the year for a same-year range (`سبتمبر – ديسمبر`) — Stage 8
/// copy pass follows the design; cross-year ranges keep both years.
String historyMonthRange(DateTime first, DateTime last, Locale locale) {
  final l = locale.toString();
  final a = DateFormat.MMM(l).format(first.toLocal());
  final b = DateFormat.MMM(l).format(last.toLocal());
  if (first.year == last.year) {
    return locale.languageCode == 'ar'
        ? '$a – $b'
        : '$a – $b ${DateFormat.y(l).format(last.toLocal())}';
  }
  return '$a ${DateFormat.y(l).format(first.toLocal())} – '
      '$b ${DateFormat.y(l).format(last.toLocal())}';
}

/// Quantity without trailing-zero noise: `2`, `1.5` (never `2.0`).
String historyQty(num qty) =>
    qty == qty.roundToDouble() ? qty.toInt().toString() : '$qty';

/// Western `#,##0.00` digits **without** the currency code, for the
/// fields where the design omits it (record unit price `185.00 / L`,
/// chart strip `160.00`).
String moneyDigits(num amount) =>
    NumberFormat('#,##0.00', 'en_US').format(amount);
