import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  final p = PlanFixture(completeDraft(PlanPreset.employee));
  const oct = MonthRef(2026, 10);
  const nov = MonthRef(2026, 11);
  const dec = MonthRef(2026, 12);
  const jan = MonthRef(2027, 1);
  final months = [p.month(oct), p.month(nov), p.month(dec), p.month(jan)];
  PlanMonth monthOf(MonthRef ref) => months.firstWhere((x) => x.ref == ref);

  CategoryRemoval remove(String name, List<PlanEntry> entries) =>
      planCategoryRemoval(
        category: p[name],
        months: months,
        entries: entries,
        current: nov,
      );

  test('a new category joins the current month and later ones only', () {
    expect(monthsForNewCategory(months, nov).map((x) => x.ref), [
      nov,
      dec,
      jan,
    ]);
  });

  test('Savings can never be removed', () {
    expect(remove('Savings', const []), isA<CannotRemoveSavings>());
  });

  test('a category with no entries is deleted', () {
    expect(remove('Food', const []), isA<DeleteCategory>());
    final deleted = p
        .entry(monthOf(oct), 'Food', 100)
        .copyWith(deletedAt: () => 1);
    expect(remove('Food', [deleted]), isA<DeleteCategory>());
  });

  test('with entries only in past months, it is archived from this month', () {
    final entries = [p.entry(monthOf(oct), 'Food', 100)];
    expect(remove('Food', entries), const ArchiveCategory(nov));
  });

  test('with entries this month, it is archived from next month', () {
    final entries = [
      p.entry(monthOf(oct), 'Food', 100),
      p.entry(monthOf(nov), 'Food', 100),
    ];
    expect(remove('Food', entries), const ArchiveCategory(dec));
  });

  test('with entries in a later month, it stays until after that month', () {
    final entries = [p.entry(monthOf(dec), 'Food', 100)];
    expect(remove('Food', entries), const ArchiveCategory(jan));
  });

  test('the months that lose an archived category', () {
    final lost = monthsLosingCategory(months, p['Food'].id, dec);
    expect(lost.map((x) => x.ref), [dec, jan]);
  });

  test('changing the income mode applies from the current month on', () {
    final updated = applyIncomeModeFrom(
      months: months,
      plan: p.plan.copyWith(defaultDailyRate: () => 50000),
      mode: IncomeMode.dailyRate,
      current: nov,
      now: 99,
    );
    expect(updated.map((x) => x.ref), [nov, dec, jan]);
    expect(updated.every((x) => x.incomeMode == IncomeMode.dailyRate), isTrue);
    expect(updated.first.dailyRate, 50000);
    expect(updated.first.updatedAt, 99);
    // The fixed amount stays stored, so switching back loses nothing.
    expect(updated.first.monthlyIncome, monthOf(nov).monthlyIncome);
  });

  test('months already in the new mode are left alone', () {
    final updated = applyIncomeModeFrom(
      months: months,
      plan: p.plan,
      mode: IncomeMode.fixedMonthly,
      current: nov,
      now: 99,
    );
    expect(updated, isEmpty);
  });
}
