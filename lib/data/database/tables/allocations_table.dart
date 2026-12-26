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

  /// Unused since schema 6, like [unitRateMinor]: the quantity of the old
  /// `rate_quantity` categories. Kept so the conversion to expenses can
  /// still be checked. Never read or write either one.
  IntColumn get units => integer().nullable()();

  /// Unused since schema 6: the old price per unit.
  IntColumn get unitRateMinor => integer().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (unit_rate_minor IS NULL OR unit_rate_minor >= 0)',
  ];
}
