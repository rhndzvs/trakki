import 'package:drift/drift.dart';

import 'base_columns.dart';

// Unique only among live rows, so a soft-deleted budget never blocks a new one.
@DataClassName('PeriodBudgetRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX period_budgets_period_key_live '
  'ON period_budgets (period_key) '
  'WHERE deleted_at IS NULL',
)
class PeriodBudgetsTable extends Table with BaseColumns {
  @override
  String get tableName => 'period_budgets';

  TextColumn get periodKey => text()();

  BoolColumn get addUnallocatedToSavings =>
      boolean().withDefault(const Constant(true))();
}
