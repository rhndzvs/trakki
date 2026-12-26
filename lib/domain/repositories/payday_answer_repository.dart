import '../models/paydays.dart';

/// What the user said about paydays that were not received. At most one live
/// answer per source and payday.
abstract interface class PaydayAnswerRepository {
  /// Every live answer, by payday, then id.
  Stream<List<PaydayAnswer>> watchAll();

  /// "Not yet": do not ask again on the day [on].
  Future<void> hide(
    String incomeSourceId,
    DateTime payday, {
    required DateTime on,
  });

  /// Never ask about this payday again.
  Future<void> skip(String incomeSourceId, DateTime payday);

  /// Soft delete. Does nothing when there is no answer.
  Future<void> clear(String incomeSourceId, DateTime payday);
}
