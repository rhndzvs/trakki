import 'package:drift/drift.dart';

import 'base_columns.dart';
import 'categories_table.dart';

// Unique only among live rows, so a soft-deleted allocation never blocks a
// new one for the same category and period.
@DataClassName('AllocationRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX allocations_period_category_live '
  'ON allocations (period_key, category_id) '
  'WHERE deleted_at IS NULL',
)
class AllocationsTable extends Table with BaseColumns {
  @override
  String get tableName => 'allocations';

  TextColumn get periodKey => text()();

  TextColumn get categoryId => text().references(CategoriesTable, #id)();

  /// `percent` or `fixed`.
  TextColumn get mode => text()();

  /// Basis points if `percent`, centavos if `fixed`.
  IntColumn get value => integer()();

  /// Quantity for `rate_quantity` categories, for example onsite days.
  IntColumn get units => integer().nullable()();
}
