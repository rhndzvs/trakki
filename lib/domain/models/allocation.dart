import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/money/money.dart';

part 'allocation.freezed.dart';

enum AllocationMode {
  /// [Allocation.value] is basis points of total income (3000 = 30%).
  percent,

  /// [Allocation.value] is an amount in centavos.
  fixed,
}

/// How much of a period's income goes to one category.
@freezed
abstract class Allocation with _$Allocation {
  const Allocation._();

  const factory Allocation({
    required String id,
    required String periodKey,
    required String categoryId,
    required AllocationMode mode,

    /// Basis points if [mode] is percent, centavos if fixed.
    required int value,

    /// Quantity for rate × quantity categories, for example onsite days.
    int? units,

    /// This period's price per unit, for rate × quantity categories only.
    /// The category's own rate is just the default for new allocations.
    Money? unitRate,
  }) = _Allocation;

  /// The amount, for fixed allocations only.
  Money? get fixedAmount => mode == AllocationMode.fixed ? Money(value) : null;

  /// The basis points, for percent allocations only.
  int? get basisPoints => mode == AllocationMode.percent ? value : null;
}
