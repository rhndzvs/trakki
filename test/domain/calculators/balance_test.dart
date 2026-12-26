import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/account_balances.dart';
import 'package:trakki/domain/calculators/balance.dart';
import 'package:trakki/domain/calculators/dashboard_aggregator.dart';
import 'package:trakki/domain/calculators/dashboard_range.dart';
import 'package:trakki/domain/calculators/period_summary_batch.dart';
import 'package:trakki/domain/models/account.dart';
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

Balance balanceOf(
  PeriodResult result, {
  List<Account> accounts = const [],
  List<Transaction> transactions = const [],
}) => Balance.from(
  result,
  AccountBalances.from(
    accounts: accounts,
    corrections: const [],
    transactions: transactions,
    transfers: const [],
    period: nov,
  ),
);

Transaction spend(String id, int minor, {String? accountId}) =>
    expense(id, minor, day(2026, 11, 10), accountId: accountId);

/// Checks income and expenses, and that they equal Insights' figures for
/// the same period.
void expectFlow(
  PeriodResult result, {
  required int income,
  required int expenses,
}) {
  final b = balanceOf(result);
  expect(b.income, Money(income));
  expect(b.expenses, Money(expenses));

  final insights = DashboardAggregator.summarize(
    results: [result],
    range: const ThisPeriodRange(),
    currentKey: nov.key,
  );
  expect(b.income, insights.totalIncome);
  expect(b.expenses, insights.totalSpent);
}

void main() {
  group('income and expenses of the period', () {
    test('PRD 6.5 reference case: commute is an expense', () {
      expectFlow(resultOf(), income: 1400000, expenses: 176000);
    });

    test('money saved is not an expense', () {
      expectFlow(
        resultOf(
          transactions: [spend('Wants', 35000), spend('Savings', 420000)],
        ),
        income: 1400000,
        expenses: 211000,
      );
    });

    test('one-off income counts', () {
      expectFlow(
        resultOf(transactions: [income(100000, day(2026, 11, 5))]),
        income: 1500000,
        expenses: 176000,
      );
    });

    test('spending in an archived category counts', () {
      final old = category('Old', sortOrder: 4, archived: true);
      expectFlow(
        resultOf(
          categories: [...intern, old],
          transactions: [spend('Old', 10000)],
        ),
        income: 1400000,
        expenses: 186000,
      );
    });

    test('no income: an expense brings commute with it', () {
      expectFlow(
        resultOf(units: null, transactions: [spend('Wants', 35000)]),
        income: 0,
        expenses: 211000,
      );
    });

    test('only onsite days: zero, like the rest of Home', () {
      final result = resultOf(units: null);
      expect(result.summary.totalSpent, const Money(176000));
      expectFlow(result, income: 0, expenses: 0);
    });
  });

  group('the total', () {
    test('is unknown without an active account, never zero', () {
      expect(balanceOf(resultOf()).total, isNull);
      expect(balanceOf(resultOf()).isBelowZero, isFalse);
      final archived = balanceOf(
        resultOf(),
        accounts: [account('Old', 5000, archived: true)],
      );
      expect(archived.total, isNull);
      expect(archived.change, Money.zero);
    });

    test('is what the accounts hold, whatever income and commute are', () {
      final b = balanceOf(resultOf(), accounts: [account('Cash', 50000)]);
      expect(b.total, const Money(50000));
      expect(b.change, Money.zero);
      expect(b.income, const Money(1400000));
      expect(b.expenses, const Money(176000));
    });

    test('exactly zero is not below zero; one centavo less is', () {
      final cash = [account('Cash', 10000)];
      Balance after(int minor) {
        final t = [spend('Wants', minor, accountId: 'Cash')];
        return balanceOf(
          resultOf(transactions: t),
          accounts: cash,
          transactions: t,
        );
      }

      expect(after(10000).total, Money.zero);
      expect(after(10000).isBelowZero, isFalse);
      expect(after(10001).total, const Money(-1));
      expect(after(10001).isBelowZero, isTrue);
      expect(after(10001).change, const Money(-10001));
    });
  });
}
