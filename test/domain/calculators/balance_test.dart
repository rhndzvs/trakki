import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/balance.dart';
import 'package:trakki/domain/calculators/dashboard_aggregator.dart';
import 'package:trakki/domain/calculators/dashboard_range.dart';
import 'package:trakki/domain/calculators/period_summary_batch.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

final commute = category('Commute', kind: CategoryKind.rateQuantity);
final savings = category('Savings', kind: CategoryKind.savings, sortOrder: 1);
final wants = category('Wants', sortOrder: 2);
final family = category('Family', sortOrder: 3);
final intern = [commute, savings, wants, family];

/// The PRD 6.5 plan, with 8 onsite days at ₱220.
final internPlan = [
  fixed('Commute', 176000, units: 8, unitRate: const Money(22000)),
  percent('Savings', 3000),
  percent('Wants', 2000),
  percent('Family', 3000),
];

/// November through the same path as Home and Budget, with ₱700 × [units].
PeriodResult resultOf({
  List<Category>? categories,
  List<Allocation>? allocations,
  List<Transaction> transactions = const [],
  int? units = 20,
}) => PeriodSummaryBatch.build(
  periods: [nov],
  today: day(2026, 11, 20),
  categories: categories ?? intern,
  sources: [perDaySource('Job', 70000)],
  allocations: allocations ?? internPlan,
  periodIncomes: [incomeRow('Job', amountMinor: 70000, units: units)],
  periodBudgets: const [],
  transactions: transactions,
).single;

Transaction spend(String id, int minor) =>
    expense(id, minor, day(2026, 11, 10));

/// Checks the three amounts, that they add up, and that expenses equal
/// Home's Total spent for the same period.
void expectBalance(
  PeriodResult result, {
  required int income,
  required int expenses,
  required int balance,
}) {
  final b = Balance.from(result);
  expect(b.income, Money(income));
  expect(b.expenses, Money(expenses));
  expect(b.amount, Money(balance));
  expect(b.income - b.expenses, b.amount);

  final home = DashboardAggregator.summarize(
    results: [result],
    range: const ThisPeriodRange(),
    currentKey: nov.key,
  );
  expect(b.income, home.totalIncome);
  expect(b.expenses, home.totalSpent);
}

void main() {
  test('PRD 6.5 reference case: income minus commute', () {
    expectBalance(
      resultOf(),
      income: 1400000,
      expenses: 176000, // 8 × ₱220
      balance: 1224000,
    );
  });

  test('spending lowers it; money saved stays in it', () {
    expectBalance(
      resultOf(transactions: [spend('Wants', 35000), spend('Savings', 420000)]),
      income: 1400000,
      expenses: 211000,
      balance: 1189000,
    );
  });

  test('one-off income counts', () {
    expectBalance(
      resultOf(transactions: [income(100000, day(2026, 11, 5))]),
      income: 1500000,
      expenses: 176000,
      balance: 1324000,
    );
  });

  test('spending in an archived category counts', () {
    final old = category('Old', sortOrder: 4, archived: true);
    expectBalance(
      resultOf(
        categories: [...intern, old],
        transactions: [spend('Old', 10000)],
      ),
      income: 1400000,
      expenses: 186000,
      balance: 1214000,
    );
  });

  test('spending exactly the income is zero, not below it', () {
    final result = resultOf(transactions: [spend('Wants', 1224000)]);
    expectBalance(result, income: 1400000, expenses: 1400000, balance: 0);
    expect(Balance.from(result).isBelowZero, isFalse);
  });

  test('one centavo more is below zero', () {
    final result = resultOf(transactions: [spend('Wants', 1224001)]);
    expectBalance(result, income: 1400000, expenses: 1400001, balance: -1);
    expect(Balance.from(result).isBelowZero, isTrue);
  });

  group('no income', () {
    test('with an expense: below zero, commute included', () {
      expectBalance(
        resultOf(units: null, transactions: [spend('Wants', 35000)]),
        income: 0,
        expenses: 211000,
        balance: -211000,
      );
    });

    test('only onsite days: all zero, like the rest of Home', () {
      final result = resultOf(units: null);
      expect(result.summary.totalSpent, const Money(176000));
      expectBalance(result, income: 0, expenses: 0, balance: 0);
      expect(Balance.from(result).isBelowZero, isFalse);
    });

    test('nothing at all: all zero', () {
      expectBalance(
        resultOf(categories: [], allocations: [], units: null),
        income: 0,
        expenses: 0,
        balance: 0,
      );
    });
  });
}
