import 'package:drift/drift.dart';

import '../domain/domain.dart';
import 'app_database.dart';

/// Conversions between Drift rows and domain models.
extension SettingsRowMapper on SettingsRow {
  BudgetSettings toDomain() => BudgetSettings(
    internshipStart: internshipStart,
    internshipEnd: internshipEnd,
    commuteRatePerDay: commuteRatePerDay,
    maxMonthlyCommuteBudget: maxMonthlyCommuteBudget,
    defaultDailyRate: defaultDailyRate,
    defaultSavingsPct: defaultSavingsPct,
    defaultWantsPct: defaultWantsPct,
    defaultFamilyPct: defaultFamilyPct,
  );
}

SettingsTableCompanion settingsToCompanion(BudgetSettings s) =>
    SettingsTableCompanion.insert(
      id: const Value(1),
      internshipStart: s.internshipStart,
      internshipEnd: s.internshipEnd,
      commuteRatePerDay: s.commuteRatePerDay,
      maxMonthlyCommuteBudget: s.maxMonthlyCommuteBudget,
      defaultDailyRate: Value(s.defaultDailyRate),
      defaultSavingsPct: s.defaultSavingsPct,
      defaultWantsPct: s.defaultWantsPct,
      defaultFamilyPct: s.defaultFamilyPct,
    );

extension MonthRowMapper on MonthRow {
  MonthRecord toDomain() => MonthRecord(
    id: id,
    year: year,
    month: month,
    inputs: MonthInputs(
      dailyRate: dailyRate,
      internshipDays: internshipDays,
      onsiteDays: onsiteDays,
      savingsPct: savingsPct,
      wantsPct: wantsPct,
      familyPct: familyPct,
    ),
  );
}

MonthsTableCompanion inputsToCompanion(MonthInputs i) => MonthsTableCompanion(
  dailyRate: Value(i.dailyRate),
  internshipDays: Value(i.internshipDays),
  onsiteDays: Value(i.onsiteDays),
  savingsPct: Value(i.savingsPct),
  wantsPct: Value(i.wantsPct),
  familyPct: Value(i.familyPct),
);

extension EntryRowMapper on EntryRow {
  Entry toDomain() =>
      Entry(id: id, category: category, date: date, note: note, amount: amount);
}
