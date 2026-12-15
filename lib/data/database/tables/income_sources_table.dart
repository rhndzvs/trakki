import 'package:drift/drift.dart';

import 'base_columns.dart';

@DataClassName('IncomeSourceRow')
class IncomeSourcesTable extends Table with BaseColumns {
  @override
  String get tableName => 'income_sources';

  TextColumn get name => text()();

  /// `fixed` or `per_day`.
  TextColumn get payModel => text()();

  /// Fixed amount per period, or the daily rate for `per_day`. Centavos.
  IntColumn get amountMinor => integer()();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// The first period (`YYYY-MM`) the source earns in. Periods before it
  /// never get a `period_income` row.
  TextColumn get startsInPeriod => text()();

  /// The last period the source earns in, set when it is archived. Null
  /// while it is active. Keys compare as text.
  TextColumn get endsInPeriod => text().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (ends_in_period IS NULL OR ends_in_period >= starts_in_period)',
  ];
}
