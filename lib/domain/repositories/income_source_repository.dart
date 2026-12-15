import '../../core/money/money.dart';
import '../models/income_source.dart';

/// Writes throw `ValidationException` when a rule is broken.
abstract interface class IncomeSourceRepository {
  /// Sources that are not archived, oldest first.
  Stream<List<IncomeSource>> watchActive();

  /// All sources including archived ones, oldest first. Past periods need
  /// archived sources so their saved income still counts.
  Stream<List<IncomeSource>> watchAll();

  Future<IncomeSource?> getById(String id);

  Future<IncomeSource> add({
    required String name,
    required PayModel payModel,
    required Money amount,
  });

  Future<void> rename(String id, String name);

  /// Sets the default fixed amount or daily rate, depending on the pay model.
  /// Only periods created afterwards use it; existing periods keep their own.
  Future<void> changeAmount(String id, Money amount);

  /// Hides the source from new periods. Existing periods keep counting it.
  Future<void> archive(String id);

  Future<void> unarchive(String id);

  /// Soft delete.
  Future<void> delete(String id);
}
