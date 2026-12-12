import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'locale_codes.dart';

const _kLocaleKey = 'app_locale';

/// User-selected app locale (NFR-02: full AR/EN support).
/// null = follow system.
final localeProvider =
    AsyncNotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);

class LocaleNotifier extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kLocaleKey);
    return code == null ? null : Locale(code);
  }

  /// Toggles between Arabic and English (wraps through system).
  Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    final current = state.value;
    final next = switch (current?.languageCode) {
      kLocaleAr => kLocaleEn,
      kLocaleEn => kLocaleAr,
      // System or unknown: pick based on current direction — start with ar.
      _ => kLocaleAr,
    };
    await prefs.setString(_kLocaleKey, next);
    state = AsyncData(Locale(next));
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, locale.languageCode);
    state = AsyncData(locale);
  }
}
