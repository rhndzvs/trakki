import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/week_spending.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

void main() {
  final categories = [
    category('wants'),
    category('old', archived: true),
    category('savings', kind: CategoryKind.savings),
    category(
      'commute',
      kind: CategoryKind.rateQuantity,
      unitRate: const Money(22000),
    ),
  ];

  WeekSpending week(List<Transaction> transactions, DateTime today) =>
      WeekSpending.from(
        transactions: transactions,
        categories: categories,
        today: today,
      );

  List<int> amounts(WeekSpending w) => [for (final d in w.days) d.spent.minor];

  test('runs from Sunday to Saturday, whatever day today is', () {
    // Dec 20, 2026 is a Sunday.
    for (var i = 0; i < 7; i++) {
      final today = day(2026, 12, 20 + i);
      final w = week([], today);
      expect(w.start, day(2026, 12, 20));
      expect(w.end, day(2026, 12, 26));
      expect(w.days, hasLength(7));
      expect([
        for (final d in w.days) d.isToday,
      ], [for (var j = 0; j < 7; j++) j == i]);
      expect([
        for (final d in w.days) d.isFuture,
      ], [for (var j = 0; j < 7; j++) j > i]);
    }
  });

  test('crosses a month and a year', () {
    final w = week([
      expense('wants', 100, day(2026, 12, 31)),
      expense('wants', 200, day(2027, 1, 1)),
    ], day(2027, 1, 2));
    expect(w.start, day(2026, 12, 27));
    expect(w.end, day(2027, 1, 2));
    expect(amounts(w), [0, 0, 0, 0, 100, 200, 0]);
  });

  test('adds up each day, and the total is the days together', () {
    final w = week([
      expense('wants', 1000, day(2026, 12, 20)),
      expense('wants', 250, day(2026, 12, 22)),
      expense('old', 50, day(2026, 12, 22)), // archived still counts
    ], day(2026, 12, 23));
    expect(amounts(w), [1000, 0, 300, 0, 0, 0, 0]);
    expect(w.total, const Money(1300));
  });

  test('leaves out income, savings, and rate × quantity', () {
    final on = day(2026, 12, 22);
    final w = week([
      income(5000, on),
      expense('savings', 5000, on),
      expense('commute', 5000, on),
      expense('unknown', 5000, on),
    ], day(2026, 12, 23));
    expect(w.total, Money.zero);
  });

  test('leaves out other weeks and days after today', () {
    final w = week([
      expense('wants', 1, day(2026, 12, 19)),
      expense('wants', 2, day(2026, 12, 24)),
      expense('wants', 4, day(2026, 12, 27)),
    ], day(2026, 12, 23));
    expect(amounts(w), List.filled(7, 0));
    expect(w.total, Money.zero);
  });
}
