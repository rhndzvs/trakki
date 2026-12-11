import 'package:trakki/domain/plan/plan_domain.dart';

import '../domain/legacy_calculator.dart';
import 'plan_fixtures.dart';

/// The Intern-preset plan, month and entries that describe the same month
/// as [inputs] and [entries] did in the internship-only app.
({PlanFixture plan, PlanMonth month, List<PlanEntry> entries}) internFromLegacy(
  LegacyInputs inputs, [
  List<LegacyEntry> entries = const [],
]) {
  final preset = presetDraft(PlanPreset.intern, DateTime.utc(2026, 11, 3));
  final fixture = PlanFixture(
    PlanDraft(
      name: preset.name,
      startDate: preset.startDate,
      endDate: preset.endDate,
      incomeMode: preset.incomeMode,
      categories: [
        for (final c in preset.categories)
          c.kind == CategoryKind.perDay
              ? c.copyWith(
                  ratePerDay: () => inputs.commuteRatePerDay,
                  monthlyCap: () => inputs.maxMonthlyCommuteBudget,
                )
              : c,
      ],
    ),
  );
  int hundredths(double pct) => (pct * 100).round();

  final month = fixture.month(
    const MonthRef(2026, 12),
    income: inputs.dailyRate,
    clearIncome: inputs.dailyRate == null,
    workdays: inputs.internshipDays,
    values: {
      'Commute': inputs.onsiteDays,
      'Savings': hundredths(inputs.savingsPct),
      'Wants': hundredths(inputs.wantsPct),
      'Family Support': hundredths(inputs.familyPct),
    },
  );
  return (
    plan: fixture,
    month: month,
    entries: [
      for (final e in entries)
        fixture.entry(month, legacyName(e.category), e.amount),
    ],
  );
}

/// The category name each legacy category became.
String legacyName(LegacyCategory c) => switch (c) {
  LegacyCategory.commute => 'Commute',
  LegacyCategory.savings => 'Savings',
  LegacyCategory.wants => 'Wants',
  LegacyCategory.familySupport => 'Family Support',
};
