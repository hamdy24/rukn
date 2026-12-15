/// Currency codes allowed per Space (FRD NFR: EGP / SAR / USD) — the one
/// place the codes are spelled, every comparison reads these.
const kCurrencyEgp = 'EGP';
const kCurrencySar = 'SAR';
const kCurrencyUsd = 'USD';

/// Allowed Space currencies in picker order.
const List<String> kSpaceCurrencies = [kCurrencyEgp, kCurrencySar, kCurrencyUsd];

/// Display symbol for a currency code (currency-picker legend only —
/// money strings render the explicit code, see `formatMoney` in
/// `formatter.dart`).
String currencySymbol(String code) => switch (code) {
      kCurrencyUsd => r'$',
      kCurrencySar => kCurrencySar,
      kCurrencyEgp => kCurrencyEgp,
      _ => code,
    };
