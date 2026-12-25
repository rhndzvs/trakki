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

    test('a symbol ending in a letter gets a space that never breaks', () {
      const aed = MoneyFormatter(symbol: 'AED');
      expect(aed.format(const Money(176000)), 'AED\u00A01,760.00');
      expect(aed.format(const Money(-32000)), '-AED\u00A0320.00');
      expect(aed.formatSigned(const Money(100000)), '+AED\u00A01,000.00');
      expect(aed.compact(const Money(90000)), 'AED\u00A0900');
      expect(aed.compact(const Money(-1500000)), '-AED\u00A015k');
      const hkd = MoneyFormatter(symbol: r'HK$');
      expect(hkd.format(const Money(176000)), r'HK$1,760.00');
      expect(hkd.compact(const Money(1500000)), r'HK$15k');
    });

    test('formatSigned puts the direction in the text', () {
      expect(formatter.formatSigned(const Money(100000)), '+₱1,000.00');
      expect(formatter.formatSigned(const Money(-25000)), '-₱250.00');
      expect(formatter.formatSigned(Money.zero), '₱0.00');
    });

    test('compact axis amounts, rounded with integer math', () {
      String c(int minor) => formatter.compact(Money(minor));
      expect(c(0), '₱0');
      expect(c(90049), '₱900');
      expect(c(100000), '₱1k');
      expect(c(145000), '₱1.5k');
      expect(c(1500000), '₱15k');
      expect(c(1449900), '₱14k');
      expect(c(99940000), '₱999k');
      expect(c(99960000), '₱1M');
      expect(c(120000000), '₱1.2M');
      expect(c(2500000000), '₱25M');
      expect(c(-1500000), '-₱15k');
    });

    test('grouped gives the text of an amount field: commas, no symbol', () {
      String g(int minor) => MoneyFormatter.grouped(Money(minor));
      expect(g(0), '0.00');
      expect(g(5), '0.05');
      expect(g(70000), '700.00');
      expect(g(176000), '1,760.00');
      expect(g(123456789), '1,234,567.89');
      expect(g(-176050), '-1,760.50');
    });

    test('plain gives a spreadsheet number: dot, no symbol, no separator', () {
      String p(int minor) => MoneyFormatter.plain(Money(minor));
      expect(p(0), '0.00');
      expect(p(1), '0.01');
      expect(p(99), '0.99');
      expect(p(100), '1.00');
      expect(p(176000), '1760.00');
      expect(p(123456), '1234.56');
      expect(p(123456789012345), '1234567890123.45');
      expect(p(-1250), '-12.50');
    });
  });
}
