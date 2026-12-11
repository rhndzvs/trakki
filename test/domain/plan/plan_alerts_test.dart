import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  final p = PlanFixture(completeDraft(PlanPreset.employee));
  final today = DateTime(2026, 12, 10);
  PlanMonthView view(PlanMonth m, [List<PlanEntry> e = const []]) =>
      buildPlanMonthView(
        plan: p.plan,
        categories: p.categories,
        month: m,
        entries: e,
      );
  PlanMonth month(
    int y,
    int mo, {
    int income = 2000000,
    Map<String, int> values = const {},
  }) => p.month(MonthRef(y, mo), income: income, values: values);

  group('alerts', () {
    test('errors count in any month; warnings only now and later', () {
      final past = month(2026, 11, values: {'Food': 9000});
      final pastSpend = month(2026, 11);
      final alerts = planAlerts([
        view(past),
        view(pastSpend, [p.entry(pastSpend, 'Wants', 999999)]),
      ], today);
      expect(alerts.map((a) => a.issue.type), [PlanIssueType.overAllocated]);
    });

    test('most urgent first, then nearest, later before earlier at a tie', () {
      final dec = month(2026, 12);
      final jan = month(2027, 1);
      final nov = month(2026, 11, income: 500000); // fixed costs too high
      final alerts = planAlerts([
        view(dec, [p.entry(dec, 'Food', 340000)]), // near limit
        view(jan, [p.entry(jan, 'Wants', 999999)]), // over budget
        view(month(2027, 1, values: {'Commute': 25})), // cap, a second January
        view(nov),
      ], today);
      expect(alerts.map((a) => a.issue.type), [
        PlanIssueType.fixedCostsTooHigh,
        PlanIssueType.overBudget,
        PlanIssueType.capExceeded,
        PlanIssueType.nearLimit,
      ]);
      expect(alerts.last.isCurrentMonth, isTrue);
      expect(alerts.last.percentUsed, 94);
    });

    test('at the same distance, the later month comes first', () {
      final nov = month(2026, 11, values: {'Food': 9000});
      final jan = month(2027, 1, values: {'Food': 9000});
      final alerts = planAlerts([view(nov), view(jan)], today);
      expect(alerts.map((a) => a.view.ref), [jan.ref, nov.ref]);
    });

    test('a dismissal hides that issue until its numbers change', () {
      final dec = month(2026, 12);
      final first = planAlerts([
        view(dec, [p.entry(dec, 'Food', 340000)]),
      ], today);
      final dismissed = dismissPlanAlert({}, first, first.single);
      expect(topPlanAlert(first, dismissed), isNull);
      expect(first.single.key, contains(p['Food'].id));

      final changed = planAlerts([
        view(dec, [p.entry(dec, 'Food', 350000)]),
      ], today);
      expect(topPlanAlert(changed, dismissed), isNotNull);
      // Keys of issues that are gone are dropped.
      expect(dismissPlanAlert(dismissed, changed, changed.single), {
        changed.single.key,
      });
    });
  });

  group('month selection', () {
    final views = [
      for (final ref in [
        const MonthRef(2027, 1),
        const MonthRef(2026, 11),
        const MonthRef(2026, 12),
      ])
        view(p.month(ref, income: 1)),
    ];

    test('the current month by default, oldest first', () {
      final choice = choosePlanMonth(views, today, null)!;
      expect(choice.months.map((v) => v.ref.month), [11, 12, 1]);
      expect(choice.month.ref, const MonthRef(2026, 12));
      expect(choice.previous!.ref, const MonthRef(2026, 11));
    });

    test('the nearest plan month when today is outside; earlier on a tie', () {
      final sorted = sortedPlanMonths(views);
      expect(defaultPlanMonthIndex(sorted, DateTime(2027, 6, 1)), 2);
      final gap = [sorted[0], sorted[2]]; // Nov and Jan
      expect(defaultPlanMonthIndex(gap, DateTime(2026, 12, 1)), 0);
    });

    test('a picked month wins while it exists', () {
      final sorted = sortedPlanMonths(views);
      expect(selectedPlanMonthIndex(sorted, today, const MonthRef(2027, 1)), 2);
      expect(selectedPlanMonthIndex(sorted, today, const MonthRef(2030, 1)), 1);
    });

    test('quick-add: the month on screen, then the last used category', () {
      final sorted = sortedPlanMonths(views);
      expect(
        quickAddPlanMonthIndex(sorted, today, openMonthId: sorted[0].month.id),
        0,
      );
      expect(quickAddPlanMonthIndex(sorted, today), 1);
      final v = sorted[1];
      expect(quickAddCategoryId(v, p['Wants'].id), p['Wants'].id);
      // Per-day categories take no entries; fall back to the first that does.
      expect(quickAddCategoryId(v, p['Commute'].id), p['Rent & Bills'].id);
      expect(quickAddCategoryId(v, null), p['Rent & Bills'].id);
    });
  });
}
