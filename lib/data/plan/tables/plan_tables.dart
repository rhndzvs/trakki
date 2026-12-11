import 'package:drift/drift.dart';

import '../../../domain/plan/category.dart';
import '../../../domain/plan/income_mode.dart';
import '../../converters/date_only_converter.dart';
import 'sync_columns.dart';

// Stage 1 storage (schema 3). Money is integer centavos, percentages are
// integer hundredths, dates are `YYYY-MM-DD` text. Unique keys cover
// soft-deleted rows too, so a deleted row is revived, never duplicated.
// Foreign keys have no cascades: rows are soft-deleted on their own.

@DataClassName('PlanRow')
class PlansTable extends Table with SyncColumns {
  @override
  String get tableName => 'plans';

  TextColumn get name => text()();
  TextColumn get startDate => text().map(const DateOnlyConverter())();
  TextColumn get endDate => text().map(const DateOnlyConverter()).nullable()();
  TextColumn get incomeMode => textEnum<IncomeMode>()();
  IntColumn get defaultMonthlyIncome => integer().nullable()();
  IntColumn get defaultDailyRate => integer().nullable()();
}

@DataClassName('CategoryRow')
class CategoriesTable extends Table with SyncColumns {
  @override
  String get tableName => 'categories';

  TextColumn get planId => text().references(PlansTable, #id)();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<CategoryKind>()();

  /// Palette and icon tokens from DESIGN.md.
  TextColumn get colorKey => text().named('color')();
  TextColumn get iconKey => text().named('icon')();
  IntColumn get position => integer()();
  IntColumn get defaultPct => integer().nullable()();
  IntColumn get defaultAmount => integer().nullable()();
  IntColumn get ratePerDay => integer().nullable()();
  IntColumn get monthlyCap => integer().nullable()();

  /// A month key such as `2027-02`, or null while in use.
  TextColumn get archivedFrom => text().nullable()();
}

@DataClassName('PlanMonthRow')
class PlanMonthsTable extends Table with SyncColumns {
  @override
  String get tableName => 'plan_months';

  TextColumn get planId => text().references(PlansTable, #id)();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  TextColumn get incomeMode => textEnum<IncomeMode>()();
  IntColumn get monthlyIncome => integer().nullable()();
  IntColumn get dailyRate => integer().nullable()();
  IntColumn get workdays => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {planId, year, month},
  ];
}

@DataClassName('MonthCategoryRow')
class MonthCategoriesTable extends Table with SyncColumns {
  @override
  String get tableName => 'month_categories';

  TextColumn get monthId => text().references(PlanMonthsTable, #id)();
  TextColumn get categoryId => text().references(CategoriesTable, #id)();
  IntColumn get pct => integer().nullable()();
  IntColumn get amount => integer().nullable()();
  IntColumn get days => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {monthId, categoryId},
  ];
}

@DataClassName('PlanEntryRow')
class PlanEntriesTable extends Table with SyncColumns {
  @override
  String get tableName => 'plan_entries';

  TextColumn get monthId => text().references(PlanMonthsTable, #id)();
  TextColumn get categoryId => text().references(CategoriesTable, #id)();
  TextColumn get date => text().map(const DateOnlyConverter())();
  TextColumn get note => text()();
  IntColumn get amount => integer()();
}
