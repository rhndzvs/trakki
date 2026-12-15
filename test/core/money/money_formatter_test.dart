import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';

void main() {
  const formatter = MoneyFormatter();

  group('MoneyFormatter', () {
    test('formats with peso symbol, separators, and two decimals', () {
      expect(formatter.format(const Money(176000)), '₱1,760.00');
      expect(formatter.format(const Money(1400000)), '₱14,000.00');
    });

    test('formats zero', () {
      expect(formatter.format(Money.zero), '₱0.00');
    });

    test('formats amounts under one peso', () {
      expect(formatter.format(const Money(5)), '₱0.05');
      expect(formatter.format(const Money(50)), '₱0.50');
    });

    test('keeps centavos', () {
      expect(formatter.format(const Money(123456)), '₱1,234.56');
    });

    test('formats negative amounts with a leading minus', () {
      expect(formatter.format(const Money(-32000)), '-₱320.00');
      expect(formatter.format(const Money(-5)), '-₱0.05');
    });

    test('formats large amounts', () {
      expect(formatter.format(const Money(100000000000)), '₱1,000,000,000.00');
      expect(
        formatter.format(const Money(123456789012345)),
        '₱1,234,567,890,123.45',
      );
    });

    test('accepts a different currency symbol', () {
      const usd = MoneyFormatter(symbol: r'$');
      expect(usd.format(const Money(176000)), r'$1,760.00');
    });

    test('formatSigned puts the direction in the text', () {
      expect(formatter.formatSigned(const Money(100000)), '+₱1,000.00');
      expect(formatter.formatSigned(const Money(-25000)), '-₱250.00');
      expect(formatter.formatSigned(Money.zero), '₱0.00');
    });
  });
}
