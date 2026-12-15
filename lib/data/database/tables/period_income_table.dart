import 'package:drift/drift.dart';

import 'base_columns.dart';
import 'income_sources_table.dart';

/// Units (workdays) for each income source in each period.
@DataClassName('PeriodIncomeRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX period_income_period_source_live '
  'ON period_income (period_key, income_source_id) '
  'WHERE deleted_at IS NULL',
)
class PeriodIncomeTable extends Table with BaseColumns {
  @override
  String get tableName => 'period_income';

  /// `YYYY-MM` of the month the period starts in.
  TextColumn get periodKey => text()();

  TextColumn get incomeSourceId => text().references(IncomeSourcesTable, #id)();

  /// Workdays for `per_day` sources. Null for `fixed`.
  IntColumn get units => integer().nullable()();
}
