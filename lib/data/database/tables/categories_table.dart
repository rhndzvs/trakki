import 'package:drift/drift.dart';

import 'base_columns.dart';

@DataClassName('CategoryRow')
class CategoriesTable extends Table with BaseColumns {
  @override
  String get tableName => 'categories';

  TextColumn get name => text()();

  /// `spending`, `savings`, or `rate_quantity`.
  TextColumn get kind => text()();

  /// Key into the icon registry. Never an icon code point.
  TextColumn get iconKey => text()();

  /// Key into the category color palette.
  TextColumn get colorKey => text()();

  /// Only for `rate_quantity`, for example 22000 for 220.00. Centavos.
  IntColumn get unitRateMinor => integer().nullable()();

  /// For example "onsite day".
  TextColumn get unitLabel => text().nullable()();

  IntColumn get sortOrder => integer()();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}
