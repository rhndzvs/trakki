import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

import '../helpers/month_views.dart';

void main() {
  // With ₱500 × 20 days in November 2026: Wants budget ₱1,648, Family
  // Support ₱2,472, commute budget ₱1,760.
  const wants = BudgetCategory.wants;
  const family = BudgetCategory.familySupport;
  final nov15 = DateTime(2026, 11, 15);

  MonthView nov({List<Entry> entries = const [], int onsite = 0, double? s}) =>
      monthView(
        2026,
        11,
        entries: entries,
        inputs: (d) => d.copyWith(onsiteDays: onsite, savingsPct: s),
      );

  MonthView dec({List<Entry> entries = const []}) =>
      monthView(2026, 12, entries: entries);

  test('nothing to say when every month is fine', () {
    expect(dashboardAlerts(internshipMonths(), nov15), isEmpty);
  });

  test('near limit: names the category and the whole percent used', () {
    // ₱1,500 of ₱1,648 is 91.0%.
    final alerts = dashboardAlerts([
      nov(entries: [spent(wants, 150000)]),
    ], nov15);
    final a = alerts.single;
    expect(a.issue.type, IssueType.nearLimit);
    expect(a.issue.category, wants);
    expect(a.percentUsed, 91);
    expect(a.isCurrentMonth, isTrue);
  });

  test('percent used rounds down, so just above 90% reads as 90%', () {
    // ₱1,484 of ₱1,648 is 90.05%.
    final a = dashboardAlerts([
      nov(entries: [spent(wants, 148400)]),
    ], nov15).single;
    expect(a.percentUsed, 90);
  });

  test('most urgent first: error, over budget, commute, near limit', () {
    final alerts = dashboardAlerts([
      nov(
        onsite: 9, // commute ₱1,980 over ₱1,760
        entries: [spent(wants, 150000), spent(family, 300000)],
      ),
      dec(),
      monthView(2027, 1, inputs: (d) => d.copyWith(savingsPct: 60)),
    ], nov15);
    expect(alerts.map((a) => a.issue.type), [
      IssueType.overAllocated,
      IssueType.overBudget,
      IssueType.commuteOverBudget,
      IssueType.nearLimit,
    ]);
  });

  test('the current month comes before later months of the same urgency', () {
    final alerts = dashboardAlerts([
      // December has 23 weekdays: Wants budget ₱1,948, so ₱1,800 is 92%.
      dec(entries: [spent(wants, 180000, month: 12)]),
      nov(entries: [spent(family, 230000)]),
    ], nov15);
    expect(alerts.map((a) => a.month.record.month), [11, 12]);
    expect(alerts.last.isCurrentMonth, isFalse);
  });

  test('past months: warnings are dropped, errors are kept', () {
    final dec10 = DateTime(2026, 12, 10);
    final alerts = dashboardAlerts([
      nov(entries: [spent(wants, 300000)], s: 60),
    ], dec10);
    expect(alerts.single.issue.type, IssueType.overAllocated);
  });

  group('dismissing', () {
    final months = [
      nov(entries: [spent(wants, 300000), spent(family, 230000)]),
    ];
    final alerts = dashboardAlerts(months, nov15);

    test('hides only that alert; the next one shows', () {
      expect(topAlert(alerts, {})!.issue.category, wants);
      final dismissed = dismissAlert({}, alerts, alerts.first);
      final next = topAlert(alerts, dismissed)!;
      expect(next.issue.category, family);
      expect(topAlert(alerts, dismissAlert(dismissed, alerts, next)), isNull);
    });

    test('the alert comes back once its numbers change', () {
      final dismissed = dismissAlert({}, alerts, alerts.first);
      final more = dashboardAlerts([
        nov(
          entries: [
            spent(wants, 300000),
            spent(wants, 1000),
            spent(family, 230000),
          ],
        ),
      ], nov15);
      expect(topAlert(more, dismissed)!.issue.category, wants);
    });

    test('the same numbers keep the same key', () {
      final again = dashboardAlerts(months, nov15);
      expect(again.first.key, alerts.first.key);
    });

    test('keys of alerts that no longer exist are dropped', () {
      final kept = dismissAlert({'old|key'}, alerts, alerts.first);
      expect(kept, {alerts.first.key});
    });
  });
}
