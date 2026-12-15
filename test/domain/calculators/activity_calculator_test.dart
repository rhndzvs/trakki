import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/activity_calculator.dart';
import 'package:trakki/domain/models/category.dart';

import 'test_fixtures.dart';

void main() {
  final categories = [
    category('wants'),
    category('savings', kind: CategoryKind.savings),
    category('old', archived: true),
  ];

  // Newest first, as the repository gives them, but deliberately not in
  // date order, to show the calculator sorts by date itself.
  final coffee = expense('wants', 15000, day(2026, 11, 5));
  final deposit = expense('savings', 100000, day(2026, 11, 10));
  final gift = income(50000, day(2026, 11, 5));
  final lunch = expense('wants', 25000, day(2026, 11, 10));
  final oldThing = expense('old', 5000, day(2026, 11, 3));
  final all = [coffee, deposit, gift, lunch, oldThing];

  ActivitySummary run(ActivityFilter filter) => ActivityCalculator.summarize(
    transactions: all,
    categories: categories,
    filter: filter,
  );

  test('groups by day, newest day first, keeping order within a day', () {
    final summary = run(const AllActivity());
    expect(summary.days.map((d) => d.date), [
      day(2026, 11, 10),
      day(2026, 11, 5),
      day(2026, 11, 3),
    ]);
    expect(summary.days[0].transactions, [deposit, lunch]);
    expect(summary.days[1].transactions, [coffee, gift]);
    expect(summary.days[2].transactions, [oldThing]);
  });

  test('totals keep saving apart from spending', () {
    final summary = run(const AllActivity());
    expect(summary.spent, const Money(45000)); // coffee, lunch, old thing
    expect(summary.saved, const Money(100000));
    expect(summary.income, const Money(50000));
  });

  test('the income filter shows only income', () {
    final summary = run(const IncomeActivity());
    expect(summary.days.single.transactions, [gift]);
    expect(summary.spent, Money.zero);
    expect(summary.income, const Money(50000));
  });

  test('a category filter shows only that category', () {
    final summary = run(const CategoryActivity('wants'));
    expect(summary.days.expand((d) => d.transactions), [lunch, coffee]);
    expect(summary.spent, const Money(40000));
    expect(summary.hasAnyInPeriod, isTrue);
  });

  test('a filter with no matches is empty but knows the period is not', () {
    final summary = run(const CategoryActivity('nothing'));
    expect(summary.isEmpty, isTrue);
    expect(summary.hasAnyInPeriod, isTrue);
  });

  test('an empty period', () {
    final summary = ActivityCalculator.summarize(
      transactions: const [],
      categories: categories,
      filter: const AllActivity(),
    );
    expect(summary.isEmpty, isTrue);
    expect(summary.hasAnyInPeriod, isFalse);
    expect(summary.spent, Money.zero);
  });

  test('filters compare by value', () {
    expect(const CategoryActivity('a'), const CategoryActivity('a'));
    expect(const CategoryActivity('a'), isNot(const CategoryActivity('b')));
    expect(const AllActivity(), isNot(const IncomeActivity()));
  });
}
