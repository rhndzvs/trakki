import 'package:drift/drift.dart';

import '../../domain/plan/plan_domain.dart';
import '../app_database.dart';

/// Conversions between Stage 1 rows and domain models.

extension PlanRowMapper on PlanRow {
  Plan toDomain() => Plan(
    id: id,
    name: name,
    startDate: startDate,
    endDate: endDate,
    incomeMode: incomeMode,
    defaultMonthlyIncome: defaultMonthlyIncome,
    defaultDailyRate: defaultDailyRate,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

PlansTableCompanion planCompanion(Plan p) => PlansTableCompanion(
  id: Value(p.id),
  name: Value(p.name),
  startDate: Value(p.startDate),
  endDate: Value(p.endDate),
  incomeMode: Value(p.incomeMode),
  defaultMonthlyIncome: Value(p.defaultMonthlyIncome),
  defaultDailyRate: Value(p.defaultDailyRate),
  createdAt: Value(p.createdAt),
  updatedAt: Value(p.updatedAt),
  deletedAt: Value(p.deletedAt),
);

extension CategoryRowMapper on CategoryRow {
  /// Throws [StateError] if the row lacks a value its kind needs; writes are
  /// validated, so that only happens if the database was changed outside
  /// the app.
  Category toDomain() {
    final rule = CategoryDraft(
      name: name,
      kind: kind,
      colorKey: colorKey,
      iconKey: iconKey,
      defaultPct: defaultPct,
      defaultAmount: defaultAmount,
      ratePerDay: ratePerDay,
      monthlyCap: monthlyCap,
    ).toRule();
    if (rule == null) throw StateError('Stored category $id is incomplete');
    return Category(
      id: id,
      planId: planId,
      name: name,
      colorKey: colorKey,
      iconKey: iconKey,
      position: position,
      rule: rule,
      archivedFrom: archivedFrom == null
          ? null
          : MonthRef.tryParse(archivedFrom!),
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
    );
  }
}

CategoriesTableCompanion categoryCompanion(Category c) {
  final d = c.toDraft();
  return CategoriesTableCompanion(
    id: Value(c.id),
    planId: Value(c.planId),
    name: Value(c.name),
    kind: Value(c.kind),
    colorKey: Value(c.colorKey),
    iconKey: Value(c.iconKey),
    position: Value(c.position),
    defaultPct: Value(d.defaultPct),
    defaultAmount: Value(d.defaultAmount),
    ratePerDay: Value(d.ratePerDay),
    monthlyCap: Value(d.monthlyCap),
    archivedFrom: Value(c.archivedFrom?.key),
    createdAt: Value(c.createdAt),
    updatedAt: Value(c.updatedAt),
    deletedAt: Value(c.deletedAt),
  );
}

extension PlanMonthRowMapper on PlanMonthRow {
  PlanMonth toDomain(List<MonthCategoryInput> inputs) => PlanMonth(
    id: id,
    planId: planId,
    year: year,
    month: month,
    incomeMode: incomeMode,
    monthlyIncome: monthlyIncome,
    dailyRate: dailyRate,
    workdays: workdays,
    inputs: inputs,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

PlanMonthsTableCompanion monthCompanion(PlanMonth m) =>
    PlanMonthsTableCompanion(
      id: Value(m.id),
      planId: Value(m.planId),
      year: Value(m.year),
      month: Value(m.month),
      incomeMode: Value(m.incomeMode),
      monthlyIncome: Value(m.monthlyIncome),
      dailyRate: Value(m.dailyRate),
      workdays: Value(m.workdays),
      createdAt: Value(m.createdAt),
      updatedAt: Value(m.updatedAt),
      deletedAt: Value(m.deletedAt),
    );

extension MonthCategoryRowMapper on MonthCategoryRow {
  MonthCategoryInput toDomain() => MonthCategoryInput(
    id: id,
    monthId: monthId,
    categoryId: categoryId,
    pct: pct,
    amount: amount,
    days: days,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

MonthCategoriesTableCompanion inputCompanion(MonthCategoryInput i) =>
    MonthCategoriesTableCompanion(
      id: Value(i.id),
      monthId: Value(i.monthId),
      categoryId: Value(i.categoryId),
      pct: Value(i.pct),
      amount: Value(i.amount),
      days: Value(i.days),
      createdAt: Value(i.createdAt),
      updatedAt: Value(i.updatedAt),
      deletedAt: Value(i.deletedAt),
    );

extension PlanEntryRowMapper on PlanEntryRow {
  PlanEntry toDomain() => PlanEntry(
    id: id,
    monthId: monthId,
    categoryId: categoryId,
    date: date,
    note: note,
    amount: amount,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

PlanEntriesTableCompanion entryCompanion(PlanEntry e) =>
    PlanEntriesTableCompanion(
      id: Value(e.id),
      monthId: Value(e.monthId),
      categoryId: Value(e.categoryId),
      date: Value(e.date),
      note: Value(e.note),
      amount: Value(e.amount),
      createdAt: Value(e.createdAt),
      updatedAt: Value(e.updatedAt),
      deletedAt: Value(e.deletedAt),
    );
