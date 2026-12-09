import 'package:drift/drift.dart';

import '../domain/category.dart';
import 'converters.dart';

/// App settings. Holds at most one row (id 1); no row means setup has not
/// been completed yet. Money columns are centavos.
@DataClassName('SettingsRow')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get internshipStart => text().map(const DateOnlyConverter())();
  TextColumn get internshipEnd => text().map(const DateOnlyConverter())();
  IntColumn get commuteRatePerDay => integer()();
  IntColumn get maxMonthlyCommuteBudget => integer()();
  IntColumn get defaultDailyRate => integer().nullable()();
  RealColumn get defaultSavingsPct => real()();
  RealColumn get defaultWantsPct => real()();
  RealColumn get defaultFamilyPct => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One row per calendar month of the internship. Money columns are centavos.
@DataClassName('MonthRow')
class MonthsTable extends Table {
  @override
  String get tableName => 'months';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  IntColumn get dailyRate => integer().nullable()();
  IntColumn get internshipDays => integer()();
  IntColumn get onsiteDays => integer()();
  RealColumn get savingsPct => real()();
  RealColumn get wantsPct => real()();
  RealColumn get familyPct => real()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {year, month},
  ];
}

/// Itemized Savings, Wants and Family Support entries. Amount is centavos.
@DataClassName('EntryRow')
class EntriesTable extends Table {
  @override
  String get tableName => 'entries';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthId =>
      integer().references(MonthsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get category => textEnum<BudgetCategory>()();
  TextColumn get date => text().map(const DateOnlyConverter())();
  TextColumn get note => text()();
  IntColumn get amount => integer()();
}
