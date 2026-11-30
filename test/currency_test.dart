import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/utils/currency.dart';
import 'package:rukn/features/spaces/space_model.dart';

void main() {
  group('formatMoney (NFR-02)', () {
    test('EN locale renders western digits + symbol', () {
      expect(formatMoney(1234.5, 'EGP', const Locale('en')), 'EGP 1,234.50');
      expect(formatMoney(10, 'USD', const Locale('en')), r'$ 10.00');
      expect(formatMoney(99.9, 'SAR', const Locale('en')), 'SAR 99.90');
    });

    test('AR locale renders localized digits', () {
      final ar = formatMoney(1234.5, 'EGP', const Locale('ar'));
      // Arabic-Indic digits, still with the space-separated symbol.
      expect(ar, contains('١'));
      expect(ar, contains('EGP'));
    });

    test('unknown currency code falls back to itself', () {
      expect(currencySymbol('XYZ'), 'XYZ');
      expect(formatMoney(1, 'XYZ', const Locale('en')), 'XYZ 1.00');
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
      expect(space.currency, 'EGP');
    });

    test('round-trips an explicit currency', () {
      final space = Space.fromMap({
        'id': 's2',
        'name': 'KSA Home',
        'owner_id': 'u2',
        'role': 'editor',
        'currency': 'SAR',
      });
      expect(space.currency, 'SAR');
      expect(Space.fromMap(space.toMap()).currency, 'SAR');
    });
  });
}
