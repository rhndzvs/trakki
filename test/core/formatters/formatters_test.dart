import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/formatters/formatters.dart';

void main() {
  group('currency', () {
    test('formats centavos with peso sign, separators and 2 decimals', () {
      expect(Formatters.currency(176000), '₱1,760.00');
      expect(Formatters.currency(0), '₱0.00');
      expect(Formatters.currency(5), '₱0.05');
      expect(Formatters.currency(100000000), '₱1,000,000.00');
    });

    test('formats negatives with a leading minus', () {
      expect(Formatters.currency(-32000), '-₱320.00');
    });
  });

  test('compactPeso', () {
    expect(Formatters.compactPeso(0), '₱0');
    expect(Formatters.compactPeso(95000), '₱950');
    expect(Formatters.compactPeso(200000), '₱2k');
    expect(Formatters.compactPeso(150000), '₱1.5k');
    expect(Formatters.compactPeso(120000000), '₱1.2M');
  });

  test('percent', () {
    expect(Formatters.percent(30), '30%');
    expect(Formatters.percent(12.5), '12.5%');
    expect(Formatters.percent(12.25), '12.25%');
    expect(Formatters.percent(110), '110%');
  });

  test('editable values have no symbols', () {
    expect(Formatters.editableAmount(22000), '220');
    expect(Formatters.editableAmount(176050), '1760.50');
    expect(Formatters.editableAmount(5), '0.05');
    expect(Formatters.editablePercent(30), '30');
    expect(Formatters.editablePercent(12.5), '12.5');
  });

  test('dateRange', () {
    expect(
      Formatters.dateRange(DateTime(2026, 11, 3), DateTime(2026, 11, 30)),
      'Nov 3, 2026 – Nov 30, 2026',
    );
  });

  test('dates', () {
    final d = DateTime(2026, 11, 3);
    expect(Formatters.date(d), 'Nov 3, 2026');
    expect(Formatters.shortMonth(d), 'Nov');
    expect(Formatters.monthYear(d), 'November 2026');
  });
}
