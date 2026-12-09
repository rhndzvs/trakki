import 'package:drift/drift.dart';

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
