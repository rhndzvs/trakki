import 'package:drift/drift.dart';

import 'tables/sync_columns.dart';

/// The one place that decides what a live row is. Every read of the Stage 1
/// tables goes through these, so a soft-deleted row never comes back.

/// Rows of [table] that are not soft-deleted, for joins and updates.
Expression<bool> isLive(SyncColumns table) => table.deletedAt.isNull();

extension LiveRows<T extends SyncColumns, D> on SimpleSelectStatement<T, D> {
  /// Narrows this query to rows that are not soft-deleted.
  SimpleSelectStatement<T, D> live() => this..where((t) => isLive(t));
}
