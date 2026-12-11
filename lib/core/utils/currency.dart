import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Currencies allowed per Space (FRD NFR: EGP / SAR / USD).
const List<String> kSpaceCurrencies = ['EGP', 'SAR', 'USD'];

/// Display symbol for a currency code (currency-picker legend only —
/// money strings render the explicit code, see [formatMoney]).
String currencySymbol(String code) => switch (code) {
      'USD' => r'$',
      'SAR' => 'SAR',
      'EGP' => 'EGP',
      _ => code,
    };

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
