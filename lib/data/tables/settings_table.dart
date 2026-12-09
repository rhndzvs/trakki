import 'package:drift/drift.dart';

import '../converters/date_only_converter.dart';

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
