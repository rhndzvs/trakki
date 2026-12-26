import '../../core/money/money.dart';
import '../models/income_source.dart';
import '../models/paydays.dart';

/// Writes throw `ValidationException` when a rule is broken.
abstract interface class IncomeSourceRepository {
  /// Sources that are not archived, oldest first.
  Stream<List<IncomeSource>> watchActive();

  /// All sources including archived ones, oldest first. Past periods need
  /// archived sources so their saved income still counts.
  Stream<List<IncomeSource>> watchAll();

  Future<IncomeSource?> getById(String id);

  /// [startsInPeriod] is the first period (`YYYY-MM`) the source earns in.
  /// Only creates the source: `IncomeActions.add` also gives it its
  /// `period_income` rows.
  Future<IncomeSource> add({
    required String name,
    required PayModel payModel,
    required Money amount,
    required String startsInPeriod,
    Paydays paydays = Paydays.none,
    String? accountId,
    DateTime? paydaysFrom,
  });

  Future<void> rename(String id, String name);

  /// Sets when the source pays, the account it goes to, and the first day
  /// the app may ask about.
  Future<void> setPaydays(
    String id, {
    required Paydays paydays,
    required String? accountId,
    required DateTime? paydaysFrom,
  });

  /// Sets the default fixed amount or daily rate, depending on the pay model.
  /// Only periods created afterwards use it; existing periods keep their own.
  Future<void> changeAmount(String id, Money amount);

  /// Archives the source with [endsInPeriod] as its last period. Periods up
  /// to it keep their rows and income; later periods never get a row.
  Future<void> archive(String id, {required String endsInPeriod});

  /// Makes the source active again from [startsInPeriod] on, with no last
  /// period. Existing rows are kept; periods in between stay empty.
  Future<void> unarchive(String id, {required String startsInPeriod});

  /// Moves every first and last period that is after [periodKey] back to
  /// [periodKey], for live sources (archived ones included). Used when the
  /// month start day changes and today's period gets an earlier key: a
  /// source that started in today's old key must still count in today's new
  /// one, and an archived source must not earn in a period that starts after
  /// it was archived. Nothing else changes. Returns how many sources changed.
  Future<int> clampToPeriod(String periodKey);

  /// Soft delete.
  Future<void> delete(String id);
}
