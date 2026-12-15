import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/utils/currency.dart';
import 'package:rukn/core/utils/formatter.dart';
import 'package:rukn/features/spaces/space_model.dart';

void main() {
  group('formatMoney (NFR-02, D-011 + D-015)', () {
    test('EN locale renders western digits, number-first with code', () {
      expect(formatMoney(1234.5, 'EGP', const Locale('en')), '1,234.50 EGP');
      expect(formatMoney(10, 'USD', const Locale('en')), '10.00 USD');
      expect(formatMoney(99.9, 'SAR', const Locale('en')), '99.90 SAR');
    });

    test('AR locale renders western digits (designMd rule, D-011)', () {
      final ar = formatMoney(1234.5, 'EGP', const Locale('ar'));
      // Western digits + en_US grouping in both locales — no Arabic-Indic
      // numerals and no ar_EG separators inside money strings.
      expect(ar, '1,234.50 EGP');
      expect(ar, isNot(contains('١')));
    });

    test('unknown currency code falls back to itself', () {
      expect(currencySymbol('XYZ'), 'XYZ');
      expect(formatMoney(1, 'XYZ', const Locale('en')), '1.00 XYZ');
    });
  });

  group('Space currency', () {
    test('defaults to EGP when column missing (pre-0006 rows)', () {
      final space = Space.fromMap({
        'id': 's1',
        'name': 'Home',
        'owner_id': 'u1',
        'role': 'owner',
      });
      expect(space.currency, kCurrencyEgp);
    });

    test('round-trips an explicit currency', () {
      final space = Space.fromMap({
        'id': 's2',
        'name': 'KSA Home',
        'owner_id': 'u2',
        'role': 'editor',
        'currency': 'SAR',
      });
      expect(space.currency, kCurrencySar);
      expect(Space.fromMap(space.toMap()).currency, kCurrencySar);
    });
  });
}
