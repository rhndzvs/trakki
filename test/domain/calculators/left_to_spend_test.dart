import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/domain/calculators/left_to_spend.dart';
import 'package:trakki/domain/calculators/period_summary.dart';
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

/// The PRD 6.5 plan.
final internPlan = [
  fixed('Commute', 176000, units: 8, unitRate: const Money(22000)),
  percent('Savings', 3000),
  percent('Wants', 2000),
  percent('Family', 3000),
];

/// November through the same path as Home and Budget, with ₱700 × [units].
PeriodSummary summaryOf({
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
).single.summary;

Transaction spend(String id, int minor) =>
    expense(id, minor, day(2026, 11, 10));

List<String> names(LeftToSpend left) => [
  for (final l in left.lines) l.category.name,
];

void main() {
  group('PRD 6.5 reference case', () {
    test('adds up Wants and Family only', () {
      final left = LeftToSpend.from(summaryOf());
      expect(left.state, LeftToSpendState.ready);
      expect(left.total, const Money(700000)); // 2,800 + 4,200
      expect(names(left), ['Wants', 'Family']);
      expect(left.isOver, isFalse);
      expect(left.overBy, Money.zero);
    });

    test('spending lowers it; savings deposits do not', () {
      final left = LeftToSpend.from(
        summaryOf(transactions: [spend('Wants', 35000), spend('Savings', 999)]),
      );
      expect(left.total, const Money(665000));
      expect(left.lines.first.remaining, const Money(245000));
    });

    test('every amount is the Budget line itself', () {
      final summary = summaryOf(transactions: [spend('Wants', 35000)]);
      for (final line in LeftToSpend.from(summary).lines) {
        expect(summary.lines, contains(same(line)));
      }
    });
  });

  group('overspending', () {
    test('in one category lowers the total', () {
      final left = LeftToSpend.from(
        summaryOf(transactions: [spend('Wants', 312000)]),
      );
      expect(left.lines.first.status, CategoryStatus.over);
      expect(left.total, const Money(388000)); // 4,200 - 320
      expect(left.isOver, isFalse);
    });

    test('past the whole plan gives a positive overBy', () {
      final left = LeftToSpend.from(
        summaryOf(transactions: [spend('Wants', 732000)]),
      );
      expect(left.state, LeftToSpendState.ready);
      expect(left.isOver, isTrue);
      expect(left.total, const Money(-32000));
      expect(left.overBy, const Money(32000));
    });

    test('exactly the whole plan is a real zero', () {
      final left = LeftToSpend.from(
        summaryOf(
          transactions: [spend('Wants', 280000), spend('Family', 420000)],
        ),
      );
      expect(left.state, LeftToSpendState.ready);
      expect(left.total, Money.zero);
      expect(left.isOver, isFalse);
    });
  });

  group('archived categories follow the Budget rule', () {
    final old = category('Old', sortOrder: 4, archived: true);

    test('counted with an allocation in the period', () {
      final left = LeftToSpend.from(
        summaryOf(
          categories: [...intern, old],
          allocations: [...internPlan, fixed('Old', 50000)],
        ),
      );
      expect(names(left), ['Wants', 'Family', 'Old']);
      expect(left.total, const Money(750000));
    });

    test('counted with a transaction in the period', () {
      final left = LeftToSpend.from(
        summaryOf(
          categories: [...intern, old],
          transactions: [spend('Old', 10000)],
        ),
      );
      expect(names(left), contains('Old'));
      expect(left.total, const Money(690000));
    });

    test('left out with neither', () {
      final left = LeftToSpend.from(summaryOf(categories: [...intern, old]));
      expect(names(left), isNot(contains('Old')));
    });
  });

  group('no real figure', () {
    test('no spending categories', () {
      final left = LeftToSpend.from(summaryOf(categories: [commute, savings]));
      expect(left.state, LeftToSpendState.noCategories);
      expect(left.lines, isEmpty);
    });

    test('no spending categories wins over no income', () {
      final left = LeftToSpend.from(summaryOf(categories: [], units: null));
      expect(left.state, LeftToSpendState.noCategories);
    });

    test('no income, with percent plans', () {
      expect(
        LeftToSpend.from(summaryOf(units: null)).state,
        LeftToSpendState.noIncome,
      );
    });

    test('no income, with a fixed plan', () {
      final left = LeftToSpend.from(
        summaryOf(units: 0, allocations: [fixed('Wants', 280000)]),
      );
      expect(left.state, LeftToSpendState.noIncome);
    });

    test('nothing planned: no allocations, or allocations of zero', () {
      for (final allocations in [
        <Allocation>[],
        [fixed('Wants', 0), percent('Family', 0)],
        // A plan for savings alone is not a spending plan.
        [percent('Savings', 3000)],
      ]) {
        expect(
          LeftToSpend.from(summaryOf(allocations: allocations)).state,
          LeftToSpendState.nothingPlanned,
        );
      }
    });

    test('nothing planned but money spent is over, as on Budget', () {
      final left = LeftToSpend.from(
        summaryOf(allocations: [], transactions: [spend('Wants', 50000)]),
      );
      expect(left.state, LeftToSpendState.ready);
      expect(left.overBy, const Money(50000));
      expect(left.lines.first.isNotSet, isFalse);
      expect(left.lines.last.isNotSet, isTrue);
    });
  });
}
