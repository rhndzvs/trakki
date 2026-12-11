import 'package:drift/drift.dart';

/// The sync fields every Stage 1 table has: a UUID text id as the primary
/// key, and UTC epoch-millisecond timestamps. [deletedAt] is null while the
/// row is live; deleting sets it instead of removing the row.
mixin SyncColumns on Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
