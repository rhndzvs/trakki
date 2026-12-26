import 'package:drift/drift.dart';

import 'base_columns.dart';
import 'income_sources_table.dart';

/// Each income source's pay for one period: a snapshot of its amount (or
/// daily rate) plus the workdays. Past periods keep their own amount when the
/// source's default changes or the source is archived.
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

  /// The source's pay for this period in centavos: the fixed amount for each
  /// payday, or the daily rate for `per_day`. An input the user can edit, not
  /// a total.
  IntColumn get amountMinor => integer()();

  /// Workdays for `per_day` sources. Null for `fixed`, or not entered yet.
  IntColumn get units => integer().nullable()();

  /// How many times the fixed amount is paid in this period. Null means
  /// once, as for every row from before paydays. Always null for `per_day`.
  /// Added in schema 7, so it stays the last column.
  IntColumn get paydays => integer().nullable().customConstraint(
    'CHECK (paydays BETWEEN 1 AND 2)',
  )();

  @override
  List<String> get customConstraints => ['CHECK (amount_minor >= 0)'];
}
