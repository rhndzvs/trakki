import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/money/money.dart';

part 'period_income.freezed.dart';

/// One income source's pay in one period.
///
/// [amount] is a snapshot for this period only, so changing the source's
/// default or archiving it never changes past periods.
@freezed
abstract class PeriodIncome with _$PeriodIncome {
  const factory PeriodIncome({
    required String id,
    required String periodKey,
    required String incomeSourceId,

    /// The fixed amount for each payday, or the daily rate for per-day
    /// sources.
    required Money amount,

    /// How many times a fixed [amount] is paid in this period: 1 or 2. A
    /// snapshot, like [amount]. Not used for per-day sources.
    @Default(1) int timesPaid,

    /// Workdays for per-day sources. Null for fixed sources, or not entered
    /// yet.
    int? units,
  }) = _PeriodIncome;
}
