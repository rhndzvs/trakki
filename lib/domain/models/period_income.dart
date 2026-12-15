import 'package:freezed_annotation/freezed_annotation.dart';

part 'period_income.freezed.dart';

/// The workday count for one income source in one period.
@freezed
abstract class PeriodIncome with _$PeriodIncome {
  const factory PeriodIncome({
    required String id,
    required String periodKey,
    required String incomeSourceId,

    /// Workdays for per-day sources. Null for fixed sources.
    int? units,
  }) = _PeriodIncome;
}
