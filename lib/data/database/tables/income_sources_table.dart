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
}
