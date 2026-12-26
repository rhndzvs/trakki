import 'package:drift/drift.dart';

import 'base_columns.dart';
import 'income_sources_table.dart';

/// "Not yet" and "Skip this payday": what the user said about a payday whose
/// pay has not been received. Receiving the pay deletes the row, so undoing
/// that asks again. Added in schema 7.
@DataClassName('PaydayAnswerRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX payday_answers_source_payday_live '
  'ON payday_answers (income_source_id, payday) '
  'WHERE deleted_at IS NULL',
)
class PaydayAnswersTable extends Table with BaseColumns {
  @override
  String get tableName => 'payday_answers';

  TextColumn get incomeSourceId => text().references(IncomeSourcesTable, #id)();

  /// `YYYY-MM-DD` text, like a transaction's date.
  TextColumn get payday => text().withLength(min: 10, max: 10)();

  /// The day "Not yet" was tapped (`YYYY-MM-DD`). Hidden for that day only.
  TextColumn get hiddenOn => text().nullable()();

  /// Never ask about this payday again.
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();
}
