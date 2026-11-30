import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Currencies allowed per Space (FRD NFR: EGP / SAR / USD).
const List<String> kSpaceCurrencies = ['EGP', 'SAR', 'USD'];

/// Display symbol for a currency code.
String currencySymbol(String code) => switch (code) {
      'USD' => r'$',
      'SAR' => 'SAR',
      'EGP' => 'EGP',
      _ => code,
    };

/// Formats [amount] for [currencyCode] under [locale] (NFR-02).
///
/// Layout is always `<symbol> <number>` (predictable in both directions);
/// the number itself follows the locale's digit/separator conventions.
/// Bare `ar` has no digit data in intl, so it maps to `ar_EG` (Egyptian
/// conventions — matches the EGP default).
String formatMoney(num amount, String currencyCode, Locale locale) {
  final numberLocale =
      locale.languageCode == 'ar' ? 'ar_EG' : locale.toString();
  final digits = NumberFormat('#,##0.00', numberLocale).format(amount);
  return '${currencySymbol(currencyCode)} $digits';
}
