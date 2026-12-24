import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/budget_alerts.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/domain/calculators/period_summary.dart';
import 'package:trakki/domain/calculators/period_summary_batch.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

final _commute = category('Commute', kind: CategoryKind.rateQuantity);
final _savings = category('Savings', kind: CategoryKind.savings, sortOrder: 1);
final _wants = category('Wants', sortOrder: 2);
final _family = category('Family', sortOrder: 3);

/// The PRD 6.5 plan: Wants ₱2,800 and Family ₱4,200 of ₱14,000. Commute has
/// room for 10 days at ₱220.
List<Allocation> _plan({int days = 0}) => [
  fixed('Commute', 220000, units: days, unitRate: const Money(22000)),
  percent('Savings', 2500),
  percent('Wants', 2000),
  percent('Family', 3000),
];

/// November through the same path as Home and Budget.
PeriodSummary _summary({
  List<Category> extra = const [],
  List<Allocation>? allocations,
  List<Transaction> transactions = const [],
  int workdays = 20,
  DateTime? today,
}) => PeriodSummaryBatch.build(
  periods: [nov],
  today: today ?? day(2026, 11, 20),
  // Out of order on purpose.
  categories: [_family, _wants, _savings, _commute, ...extra],
  sources: [perDaySource('Job', 70000)],
  allocations: allocations ?? _plan(),
  periodIncomes: [incomeRow('Job', amountMinor: 70000, units: workdays)],
  periodBudgets: const [],
  transactions: transactions,
).single.summary;

Transaction _spend(String id, int minor) =>
    expense(id, minor, day(2026, 11, 10));

List<String> _names(BudgetAlerts alerts) => [
  for (final l in alerts.lines) l.category.name,
];

void main() {
  test('a plan on track has none', () {
    final alerts = BudgetAlerts.from(_summary());
    expect(alerts.isEmpty, isTrue);
    expect(alerts.count, 0);
    expect(alerts.overIncomeBy, isNull);
  });

  for (final (minor, status, listed) in [
    (251999, CategoryStatus.ok, false),
    (252000, CategoryStatus.nearLimit, true), // exactly 90%
    (279999, CategoryStatus.nearLimit, true),
    (280000, CategoryStatus.atLimit, false), // exactly used up
    (280001, CategoryStatus.over, true),
  ]) {
    test('$minor of 280000 centavos is ${status.name}: '
        '${listed ? 'listed' : 'not listed'}', () {
      final summary = _summary(transactions: [_spend('Wants', minor)]);
      expect(
        summary.lines.singleWhere((l) => l.category == _wants).status,
        status,
      );
      final alerts = BudgetAlerts.from(summary);
      expect(_names(alerts), listed ? ['Wants'] : isEmpty);
      expect(alerts.count, listed ? 1 : 0);
    });
  }

  test('spending with nothing allocated is over', () {
    final alerts = BudgetAlerts.from(
      _summary(
        extra: [category('Gifts', sortOrder: 4)],
        transactions: [_spend('Gifts', 100)],
      ),
    );
    expect(_names(alerts), ['Gifts']);
    expect(alerts.lines.single.status, CategoryStatus.over);
  });

  test('commute counts through its rate and days', () {
    List<String> after(int days) =>
        _names(BudgetAlerts.from(_summary(allocations: _plan(days: days))));
    expect(after(8), isEmpty);
    expect(after(9), ['Commute']); // 90%
    expect(after(10), isEmpty); // exactly used up
    expect(after(11), ['Commute']);
  });

  test('savings is never listed: near, at, past, or behind its target', () {
    // The target is ₱3,500 plus ₱1,300 left over.
    for (final minor in [432000, 480000, 9999999]) {
      final alerts = BudgetAlerts.from(
        _summary(transactions: [_spend('Savings', minor)]),
      );
      expect(alerts.isEmpty, isTrue, reason: '$minor');
    }
    final ended = _summary(today: day(2027, 1, 5));
    expect(
      ended.lines.singleWhere((l) => l.category == _savings).status,
      CategoryStatus.behindTarget,
    );
    expect(BudgetAlerts.from(ended).isEmpty, isTrue);
  });

  test('lines are the Budget lines, in the Budget order', () {
    final summary = _summary(
      allocations: _plan(days: 11),
      transactions: [_spend('Family', 500000), _spend('Wants', 260000)],
    );
    final alerts = BudgetAlerts.from(summary);
    expect(_names(alerts), ['Commute', 'Wants', 'Family']);
    expect(alerts.count, 3);
    for (final line in alerts.lines) {
      expect(summary.lines, contains(same(line)));
    }
  });

  test('an archived category counts only with history in the period', () {
    final old = category('Old', sortOrder: 4, archived: true);
    expect(BudgetAlerts.from(_summary(extra: [old])).isEmpty, isTrue);
    expect(
      _names(
        BudgetAlerts.from(
          _summary(extra: [old], transactions: [_spend('Old', 100)]),
        ),
      ),
      ['Old'],
    );
  });

  group('a plan over income', () {
    test('counts once, with the exact amount', () {
      // Income ₱700: 2,200 fixed + 75% of 700 is ₱2,025 over.
      final summary = _summary(workdays: 1);
      final alerts = BudgetAlerts.from(summary);
      expect(alerts.overIncomeBy, const Money(202500));
      expect(alerts.overIncomeBy, summary.overAllocatedBy);
      expect(alerts.lines, isEmpty);
      expect(alerts.count, 1);
    });

    test('adds to the categories', () {
      final alerts = BudgetAlerts.from(
        _summary(workdays: 1, transactions: [_spend('Wants', 999999)]),
      );
      expect(alerts.count, 2);
    });

    test('exactly all of the income is fine', () {
      final alerts = BudgetAlerts.from(
        _summary(allocations: [percent('Wants', 10000)]),
      );
      expect(alerts.isEmpty, isTrue);
    });
  });
}
