import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/calculators/getting_started.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

void main() {
  GettingStarted check({
    List<IncomeSource> sources = const [],
    List<Category> categories = const [],
    List<Allocation> allocations = const [],
    List<Transaction> transactions = const [],
  }) => GettingStarted.from(
    sources: sources,
    categories: categories,
    allocations: allocations,
    transactions: transactions,
  );

  const addIncome = GettingStartedStep.addIncome;
  const planBudget = GettingStartedStep.planBudget;
  const logExpense = GettingStartedStep.logExpense;

  test('nothing is done with no data', () {
    final steps = check();
    expect(steps.done, isEmpty);
    expect(steps.allDone, isFalse);
    expect(steps.hasActiveCategory, isFalse);
  });

  group('add your income', () {
    test('a fixed or per-day source does it, workdays or not', () {
      expect(check(sources: [fixedSource('job', 100)]).done, {addIncome});
      expect(check(sources: [perDaySource('job', 70000)]).done, {addIncome});
    });

    test('an archived source still counts', () {
      final steps = check(sources: [fixedSource('job', 100, archived: true)]);
      expect(steps.done, {addIncome});
    });

    test('one-off income counts, and is not an expense', () {
      final steps = check(transactions: [income(5000, day(2025, 1, 4))]);
      expect(steps.done, {addIncome});
    });
  });

  group('plan your budget', () {
    test('a percent counts even with no income', () {
      final steps = check(
        categories: [category('wants')],
        allocations: [percent('wants', 3000)],
      );
      expect(steps.done, {planBudget});
    });

    test('a fixed amount in any period counts', () {
      for (final key in ['2024-02', '2026-11', '2027-01']) {
        final steps = check(
          categories: [category('wants')],
          allocations: [fixed('wants', 1, periodKey: key)],
        );
        expect(steps.done, {planBudget}, reason: key);
      }
    });

    test('zero is not a plan', () {
      final steps = check(
        categories: [category('wants'), category('commute')],
        allocations: [percent('wants', 0), fixed('commute', 0, units: 8)],
      );
      expect(steps.done, isEmpty);
    });

    test('a category alone is not a plan', () {
      final steps = check(categories: [category('wants')]);
      expect(steps.done, isEmpty);
      expect(steps.hasActiveCategory, isTrue);
    });

    test('an archived category still counts, but is not active', () {
      final steps = check(
        categories: [category('wants', archived: true)],
        allocations: [percent('wants', 3000)],
      );
      expect(steps.done, {planBudget});
      expect(steps.hasActiveCategory, isFalse);
    });

    test('a plan for a deleted category does not count', () {
      expect(check(allocations: [percent('gone', 3000)]).done, isEmpty);
    });
  });

  group('log your first expense', () {
    test('any expense counts, from any period', () {
      final steps = check(
        categories: [category('wants')],
        transactions: [expense('wants', 100, day(2025, 1, 4))],
      );
      expect(steps.done, {logExpense});
    });

    test('a savings deposit counts', () {
      final steps = check(
        categories: [category('savings', kind: CategoryKind.savings)],
        transactions: [expense('savings', 100, day(2026, 11, 4))],
      );
      expect(steps.done, {logExpense});
    });

    test('an expense in an archived category counts', () {
      final steps = check(
        categories: [category('wants', archived: true)],
        transactions: [expense('wants', 100, day(2026, 11, 4))],
      );
      expect(steps.done, {logExpense});
    });
  });

  test('all three done', () {
    final steps = check(
      sources: [fixedSource('job', 100)],
      categories: [category('wants')],
      allocations: [percent('wants', 3000)],
      transactions: [expense('wants', 100, day(2026, 11, 4))],
    );
    expect(steps.allDone, isTrue);
    expect(GettingStartedStep.values.every(steps.isDone), isTrue);
  });
}
