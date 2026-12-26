import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/activity_calculator.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/models/transfer.dart';

import 'test_fixtures.dart';

void main() {
  final categories = [
    category('wants'),
    category('savings', kind: CategoryKind.savings),
    category('old', archived: true),
  ];

  DateTime at(int minute) => DateTime.utc(2026, 11, 12, 9, minute);
  Transaction logged(Transaction t, int minute) =>
      t.copyWith(loggedAt: at(minute));

  // Deliberately not in date order, to show the calculator sorts them.
  final coffee = logged(expense('wants', 15000, day(2026, 11, 5)), 5);
  final deposit = logged(expense('savings', 100000, day(2026, 11, 10)), 4);
  final gift = logged(income(50000, day(2026, 11, 5)), 3);
  final lunch = logged(expense('wants', 25000, day(2026, 11, 10)), 2);
  final oldThing = logged(expense('old', 5000, day(2026, 11, 3)), 1);
  final all = [coffee, deposit, gift, lunch, oldThing];

  ActivitySummary run(
    ActivityFilter filter, {
    List<Transfer> transfers = const [],
  }) => ActivityCalculator.summarize(
    transactions: all,
    transfers: transfers,
    categories: categories,
    filter: filter,
  );

  List<Transaction> shown(ActivityDay day) => [
    for (final e in day.entries) (e as TransactionEntry).transaction,
  ];

  test('groups by day, newest day first, last logged first in a day', () {
    final summary = run(const AllActivity());
    expect(summary.days.map((d) => d.date), [
      day(2026, 11, 10),
      day(2026, 11, 5),
      day(2026, 11, 3),
    ]);
    expect(shown(summary.days[0]), [deposit, lunch]);
    expect(shown(summary.days[1]), [coffee, gift]);
    expect(shown(summary.days[2]), [oldThing]);
    expect(summary.hasTransfers, isFalse);
  });

  group('transfers', () {
    final between = transfer(
      'GCash',
      'BPI',
      70000,
      day(2026, 11, 10),
      loggedAt: at(3),
    );
    final alone = transfer('BPI', 'GCash', 1, day(2026, 11, 7));

    List<String> ids(ActivitySummary s) => [
      for (final d in s.days)
        for (final e in d.entries) e.id,
    ];

    test('mix with transactions by day, then by when they were logged', () {
      final summary = run(const AllActivity(), transfers: [between, alone]);
      expect(ids(summary), [
        deposit.id,
        between.id,
        lunch.id,
        alone.id,
        coffee.id,
        gift.id,
        oldThing.id,
      ]);
      expect(summary.hasTransfers, isTrue);
    });

    test('change no total', () {
      final summary = run(const AllActivity(), transfers: [between]);
      expect(summary.spent, const Money(45000));
      expect(summary.saved, const Money(100000));
      expect(summary.income, const Money(50000));
    });

    test('have their own filter, and never show under another one', () {
      final own = run(const TransfersActivity(), transfers: [alone, between]);
      expect(ids(own), [between.id, alone.id]);
      expect([own.spent, own.saved, own.income], everyElement(Money.zero));
      for (final filter in const [
        IncomeActivity(),
        CategoryActivity('wants'),
      ]) {
        final summary = run(filter, transfers: [between]);
        expect(ids(summary), isNot(contains(between.id)));
        expect(summary.hasTransfers, isTrue, reason: 'the chip stays');
      }
    });

    test('alone still make the period not empty', () {
      final summary = ActivityCalculator.summarize(
        transactions: const [],
        transfers: [alone],
        categories: categories,
        filter: const AllActivity(),
      );
      expect(summary.hasAnyInPeriod, isTrue);
      expect(summary.isEmpty, isFalse);
    });
  });

  test('same day and same logged time: ordered by id, whatever the input '
      'order', () {
    final same = [
      for (var i = 0; i < 4; i++)
        transfer('A', 'B', 1, day(2026, 11, 7), loggedAt: at(0)),
    ];
    final expected = [for (final t in same) t.id]
      ..sort((a, b) => b.compareTo(a));
    for (final input in [same, same.reversed.toList()]) {
      final days = run(const TransfersActivity(), transfers: input).days;
      expect(days.single.entries.map((e) => e.id), expected);
    }
  });

  test('totals keep saving apart from spending', () {
    final summary = run(const AllActivity());
    expect(summary.spent, const Money(45000)); // coffee, lunch, old thing
    expect(summary.saved, const Money(100000));
    expect(summary.income, const Money(50000));
  });

  test('the income filter shows only income', () {
    final summary = run(const IncomeActivity());
    expect(shown(summary.days.single), [gift]);
    expect(summary.spent, Money.zero);
    expect(summary.income, const Money(50000));
  });

  test('a category filter shows only that category', () {
    final summary = run(const CategoryActivity('wants'));
    expect(summary.days.expand(shown), [lunch, coffee]);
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
      transfers: const [],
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
