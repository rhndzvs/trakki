import 'package:drift/drift.dart';

import 'base_columns.dart';

@DataClassName('CategoryRow')
class CategoriesTable extends Table with BaseColumns {
  @override
  String get tableName => 'categories';

  TextColumn get name => text()();

  /// `spending` or `savings`.
  TextColumn get kind => text()();

  /// Key into the icon registry. Never an icon code point.
  TextColumn get iconKey => text()();

  /// Key into the category color palette.
  TextColumn get colorKey => text()();

  /// Unused since schema 6, like [unitLabel]: the default price per unit of
  /// the old `rate_quantity` kind. Never read or write either one.
  IntColumn get unitRateMinor => integer().nullable()();

  /// Unused since schema 6: the old unit name.
  TextColumn get unitLabel => text().nullable()();

  IntColumn get sortOrder => integer()();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}
