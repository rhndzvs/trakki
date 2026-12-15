import '../domain/repositories/transaction_runner.dart';
import 'database/app_database.dart';

/// Runs work in one Drift transaction. Repository writes inside it that use
/// the same database join it (their own transactions become savepoints), so
/// any error rolls all of them back.
class DriftTransactionRunner implements TransactionRunner {
  DriftTransactionRunner(this._db);

  final AppDatabase _db;

  @override
  Future<T> run<T>(Future<T> Function() action) => _db.transaction(action);
}
