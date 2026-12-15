import '../../core/money/money.dart';
import '../models/income_source.dart';

/// Writes throw `ValidationException` when a rule is broken.
abstract interface class IncomeSourceRepository {
  /// Sources that are not archived, oldest first.
  Stream<List<IncomeSource>> watchActive();

  Future<IncomeSource?> getById(String id);

  Future<IncomeSource> add({
    required String name,
    required PayModel payModel,
    required Money amount,
  });

  Future<void> rename(String id, String name);

  /// Sets the fixed amount or the daily rate, depending on the pay model.
  Future<void> changeAmount(String id, Money amount);

  Future<void> archive(String id);

  Future<void> unarchive(String id);

  /// Soft delete.
  Future<void> delete(String id);
}
