/// Fields every stored record carries, so Stage 2 can sync it.
///
/// Timestamps are UTC epoch milliseconds. [deletedAt] is null while the
/// record is live; deleting sets it instead of removing the record.
abstract interface class SyncRecord {
  String get id;
  int get createdAt;
  int get updatedAt;
  int? get deletedAt;
}

extension SyncRecordState on SyncRecord {
  bool get isDeleted => deletedAt != null;
}
