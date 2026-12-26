import 'package:drift/drift.dart';

import 'accounts_table.dart';
import 'base_columns.dart';

@DataClassName('IncomeSourceRow')
class IncomeSourcesTable extends Table with BaseColumns {
  @override
  String get tableName => 'income_sources';

  TextColumn get name => text()();

  /// `fixed` or `per_day`.
  TextColumn get payModel => text()();

  /// Fixed amount per payday, or the daily rate for `per_day`. Centavos.
  IntColumn get amountMinor => integer()();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// The first period (`YYYY-MM`) the source earns in. Periods before it
  /// never get a `period_income` row.
  TextColumn get startsInPeriod => text()();

  /// The last period the source earns in, set when it is archived. Null
  /// while it is active. Keys compare as text.
  TextColumn get endsInPeriod => text().nullable()();

  // Added in schema 7, so they stay the last columns.

  /// Day of the month, 1 to 31 (past the month's end means its last day).
  /// Null means no set date.
  IntColumn get paydayFirst => integer().nullable().customConstraint(
    'CHECK (payday_first BETWEEN 1 AND 31)',
  )();

  /// The later of two paydays. Null with one or none.
  IntColumn get paydaySecond => integer().nullable().customConstraint(
    'CHECK (payday_second BETWEEN 1 AND 31)',
  )();

  /// The account the pay goes to. Null means not chosen.
  TextColumn get accountId =>
      text().nullable().references(AccountsTable, #id)();

  /// The first day (`YYYY-MM-DD`) the app may ask about. Null without
  /// paydays.
  TextColumn get paydaysFrom => text().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (ends_in_period IS NULL OR ends_in_period >= starts_in_period)',
  ];
}
