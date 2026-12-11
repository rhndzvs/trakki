import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';
import 'package:trakki/features/dashboard/presentation/chart_descriptions.dart';

import '../../../helpers/plan_fixtures.dart';

void main() {
  final intern = PlanFixture(internDraft());
  PlanMonthView view(MonthRef ref, List<PlanEntry> Function(PlanMonth) add) {
    final m = intern.month(ref, workdays: 20, values: {'Commute': 2});
    return buildPlanMonthView(
      plan: intern.plan,
      categories: intern.categories,
      month: m,
      entries: add(m),
    );
  }

  final s = summarizePlan(
    range: const DashboardRange.wholePlan(),
    views: [
      view(
        const MonthRef(2026, 11),
        (m) => [intern.entry(m, 'Savings', 100000)],
      ),
      view(const MonthRef(2026, 12), (_) => const []),
    ],
  );

  test('allowance lists each month', () {
    expect(
      ChartDescriptions.allowance(s),
      'Bar chart of monthly allowance. Nov: ₱10,000.00. Dec: ₱10,000.00.',
    );
  });

  test('expenses list each category per month', () {
    expect(
      ChartDescriptions.expenses(s),
      startsWith(
        'Stacked bar chart of monthly expenses by category. Nov: Commute '
        '₱440.00, Wants ₱0.00, Family Support ₱0.00.',
      ),
    );
  });

  test('savings states progress against the goal', () {
    expect(
      ChartDescriptions.savings(s),
      startsWith(
        'Line chart of savings over the internship. By Dec: saved ₱1,000.00 '
        'of a ₱8,240.00 goal.',
      ),
    );
  });

  test('budget vs actual names every category', () {
    final text = ChartDescriptions.budgetVsActual(s);
    for (final c in intern.categories) {
      expect(text, contains('${c.name}: budget'));
    }
  });
}
