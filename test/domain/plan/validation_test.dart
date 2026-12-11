import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

/// Month inputs and entries: what can and can't be saved.
void main() {
  final p = PlanFixture(completeDraft(PlanPreset.employee));
  const feb = MonthRef(2027, 2);
  final m = p.month(feb, income: 100000);

  group('month inputs', () {
    test('a fresh month is valid', () {
      expect(validatePlanMonth(m), isEmpty);
    });

    test('negative income, rate or amount', () {
      expect(validatePlanMonth(m.copyWith(monthlyIncome: () => -1)), {
        MonthInputProblem.negativeAmount,
      });
      expect(validatePlanMonth(m.copyWith(dailyRate: () => -1)), {
        MonthInputProblem.negativeAmount,
      });
      expect(validatePlanMonth(p.month(feb, values: {'Rent & Bills': -5})), {
        MonthInputProblem.negativeAmount,
      });
    });

    test('workdays and days run from 0 to the days in the month', () {
      expect(validatePlanMonth(m.copyWith(workdays: 28)), isEmpty);
      expect(validatePlanMonth(m.copyWith(workdays: 29)), {
        MonthInputProblem.workdaysOutOfRange,
      });
      expect(validatePlanMonth(m.copyWith(workdays: -1)), {
        MonthInputProblem.workdaysOutOfRange,
      });
      expect(validatePlanMonth(p.month(feb, values: {'Commute': 29})), {
        MonthInputProblem.daysOutOfRange,
      });
    });

    test('each percentage is 0 to 100; a total over 100 is allowed (shown as an error)', () {
      expect(validatePlanMonth(p.month(feb, values: {'Food': 10001})), {
        MonthInputProblem.percentOutOfRange,
      });
      expect(
        validatePlanMonth(
          p.month(feb, values: {'Food': 10000, 'Wants': 10000}),
        ),
        isEmpty,
      );
    });

    test('deleted inputs are not checked', () {
      final bad = p.month(feb, values: {'Food': 20000});
      final deleted = bad.copyWith(
        inputs: [for (final i in bad.inputs) i.copyWith(deletedAt: () => 1)],
      );
      expect(validatePlanMonth(deleted), isEmpty);
    });
  });

  group('entries', () {
    List<EntryProblem> check(PlanEntry e, String name) =>
        validatePlanEntry(e, category: p[name], month: feb);

    test('a normal entry is valid', () {
      expect(check(p.entry(m, 'Food', 100), 'Food'), isEmpty);
    });

    test('amount must be more than ₱0', () {
      expect(check(p.entry(m, 'Food', 0), 'Food'), [EntryProblem.notPositive]);
      expect(check(p.entry(m, 'Food', -1), 'Food'), [EntryProblem.notPositive]);
    });

    test('per-day categories never take entries', () {
      expect(check(p.entry(m, 'Commute', 100), 'Commute'), [
        EntryProblem.notItemized,
      ]);
    });

    test('the date must be in the month, weekends included', () {
      final outside = PlanEntry(
        id: 'e',
        monthId: m.id,
        categoryId: p['Food'].id,
        date: DateTime(2027, 3, 1),
        note: '',
        amount: 1,
        createdAt: 0,
        updatedAt: 0,
      );
      expect(check(outside, 'Food'), [EntryProblem.dateOutsideMonth]);
      expect(check(p.entry(m, 'Food', 1, day: 28), 'Food'), isEmpty);
    });

    test('notes are at most 80 characters', () {
      final long = PlanEntry(
        id: 'e',
        monthId: m.id,
        categoryId: p['Food'].id,
        date: DateTime(2027, 2, 2),
        note: 'x' * 81,
        amount: 1,
        createdAt: 0,
        updatedAt: 0,
      );
      expect(check(long, 'Food'), [EntryProblem.noteTooLong]);
    });

    test('sums count live entries of one category', () {
      final entries = [
        p.entry(m, 'Food', 100),
        p.entry(m, 'Food', 250),
        p.entry(m, 'Wants', 999),
        p.entry(m, 'Food', 5000).copyWith(deletedAt: () => 1),
      ];
      expect(sumPlanEntries(entries, p['Food'].id), 350);
    });
  });
}
