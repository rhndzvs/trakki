import 'package:freezed_annotation/freezed_annotation.dart';

part 'period_budget.freezed.dart';

/// Per-period budget settings.
@freezed
abstract class PeriodBudget with _$PeriodBudget {
  const factory PeriodBudget({
    required String id,
    required String periodKey,
    required bool addUnallocatedToSavings,
  }) = _PeriodBudget;
}
