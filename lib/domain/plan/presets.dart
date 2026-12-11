import '../calendar.dart';
import 'category.dart';
import 'category_draft.dart';
import 'income_mode.dart';
import 'plan_draft.dart';

/// The starting points offered in setup. Contents are listed in PRD.md.
enum PlanPreset { intern, student, employee, custom }

/// The Intern preset's commute, from the original app: ₱220 a day, capped
/// at ₱1,760 a month.
const internCommuteRatePerDay = 22000;
const internCommuteMonthlyCap = 176000;

/// How long the Intern preset's plan runs by default.
const internPlanMonths = 6;

/// [date] plus [months] calendar months, on the same day of the month or
/// the month's last day when it is shorter (Aug 31 + 6 months = Feb 28).
DateTime addMonths(DateTime date, int months) {
  final first = DateTime.utc(date.year, date.month + months);
  final last = lastDayOfMonth(first.year, first.month).day;
  return DateTime.utc(
    first.year,
    first.month,
    date.day > last ? last : date.day,
  );
}

/// The draft [preset] starts from on [today]. The user's own amounts
/// (income, fixed amounts, per-day rates and caps) are left empty, except
/// the Intern commute, which reproduces the original app.
PlanDraft presetDraft(PlanPreset preset, DateTime today) {
  final start = dateOnly(today);
  return switch (preset) {
    PlanPreset.intern => PlanDraft(
      name: 'Internship',
      startDate: start,
      endDate: addMonths(start, internPlanMonths),
      incomeMode: IncomeMode.dailyRate,
      categories: const [
        CategoryDraft(
          name: 'Commute',
          kind: CategoryKind.perDay,
          colorKey: 'sky',
          iconKey: 'bus',
          ratePerDay: internCommuteRatePerDay,
          monthlyCap: internCommuteMonthlyCap,
        ),
        CategoryDraft(
          name: 'Savings',
          kind: CategoryKind.savings,
          colorKey: 'emerald',
          iconKey: 'savings',
          defaultPct: 3000,
        ),
        CategoryDraft(
          name: 'Wants',
          kind: CategoryKind.percent,
          colorKey: 'amber',
          iconKey: 'shopping_bag',
          defaultPct: 2000,
        ),
        CategoryDraft(
          name: 'Family Support',
          kind: CategoryKind.percent,
          colorKey: 'violet',
          iconKey: 'favorite',
          defaultPct: 3000,
        ),
      ],
    ),
    PlanPreset.student => PlanDraft(
      name: 'Allowance',
      startDate: start,
      incomeMode: IncomeMode.fixedMonthly,
      categories: const [
        CategoryDraft(
          name: 'Transport',
          kind: CategoryKind.perDay,
          colorKey: 'sky',
          iconKey: 'bus',
        ),
        CategoryDraft(
          name: 'Food',
          kind: CategoryKind.percent,
          colorKey: 'lime',
          iconKey: 'food',
          defaultPct: 4000,
        ),
        CategoryDraft(
          name: 'School',
          kind: CategoryKind.percent,
          colorKey: 'teal',
          iconKey: 'school',
          defaultPct: 1500,
        ),
        CategoryDraft(
          name: 'Wants',
          kind: CategoryKind.percent,
          colorKey: 'amber',
          iconKey: 'shopping_bag',
          defaultPct: 1500,
        ),
        CategoryDraft(
          name: 'Savings',
          kind: CategoryKind.savings,
          colorKey: 'emerald',
          iconKey: 'savings',
          defaultPct: 3000,
        ),
      ],
    ),
    PlanPreset.employee => PlanDraft(
      name: 'Salary',
      startDate: start,
      incomeMode: IncomeMode.fixedMonthly,
      categories: const [
        CategoryDraft(
          name: 'Rent & Bills',
          kind: CategoryKind.fixedAmount,
          colorKey: 'slate',
          iconKey: 'home',
        ),
        CategoryDraft(
          name: 'Commute',
          kind: CategoryKind.perDay,
          colorKey: 'sky',
          iconKey: 'bus',
        ),
        CategoryDraft(
          name: 'Food',
          kind: CategoryKind.percent,
          colorKey: 'lime',
          iconKey: 'food',
          defaultPct: 3000,
        ),
        CategoryDraft(
          name: 'Family',
          kind: CategoryKind.percent,
          colorKey: 'violet',
          iconKey: 'favorite',
          defaultPct: 1500,
        ),
        CategoryDraft(
          name: 'Wants',
          kind: CategoryKind.percent,
          colorKey: 'amber',
          iconKey: 'shopping_bag',
          defaultPct: 1500,
        ),
        CategoryDraft(
          name: 'Savings',
          kind: CategoryKind.savings,
          colorKey: 'emerald',
          iconKey: 'savings',
          defaultPct: 2000,
        ),
      ],
    ),
    PlanPreset.custom => PlanDraft(
      name: 'My plan',
      startDate: start,
      incomeMode: IncomeMode.fixedMonthly,
      categories: const [
        CategoryDraft(
          name: 'Savings',
          kind: CategoryKind.savings,
          colorKey: 'emerald',
          iconKey: 'savings',
          defaultPct: 2000,
        ),
        CategoryDraft(
          name: 'Spending',
          kind: CategoryKind.percent,
          colorKey: 'slate',
          iconKey: 'shopping_bag',
          defaultPct: 8000,
        ),
      ],
    ),
  };
}
