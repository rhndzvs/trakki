/// Runs several repository writes as one all-or-nothing unit.
///
/// Lives in domain so use cases can ask for atomic writes without knowing
/// about the database. The data layer implements it with a real database
/// transaction.
abstract interface class TransactionRunner {
  /// Runs [action]. If it throws, every write made inside it is undone and
  /// the error is rethrown.
  Future<T> run<T>(Future<T> Function() action);
}
