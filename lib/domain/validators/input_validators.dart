import '../../core/money/money.dart';
import '../models/allocation.dart';

enum ValidationError {
  nameEmpty,
  amountNegative,
  percentOutOfRange,
  fixedNegative,
  unitsOutOfRange,

  /// A period income row for a period before the source's first period or
  /// after its last one.
  outsideSourcePeriods,
}

/// Thrown by repositories when input breaks a rule. The UI turns [error]
/// into a friendly message.
class ValidationException implements Exception {
  const ValidationException(this.error);

  final ValidationError error;

  @override
  String toString() => 'ValidationException(${error.name})';
}

/// Pure input checks (ARCHITECTURE.md section 11). Each returns the broken
/// rule, or null when the input is fine. The `ensure*` versions throw.
abstract final class InputValidators {
  /// 100% in basis points.
  static const int maxBasisPoints = 10000;

  /// No period has more than 31 days.
  static const int maxUnits = 31;

  static ValidationError? name(String value) =>
      value.trim().isEmpty ? ValidationError.nameEmpty : null;

  static ValidationError? nonNegativeAmount(Money amount) =>
      amount.isNegative ? ValidationError.amountNegative : null;

  static ValidationError? allocationValue(AllocationMode mode, int value) =>
      switch (mode) {
        AllocationMode.percent when value < 0 || value > maxBasisPoints =>
          ValidationError.percentOutOfRange,
        AllocationMode.fixed when value < 0 => ValidationError.fixedNegative,
        _ => null,
      };

  /// Null units are allowed (nothing entered yet).
  static ValidationError? units(int? value) =>
      value != null && (value < 0 || value > maxUnits)
      ? ValidationError.unitsOutOfRange
      : null;

  static void ensure(ValidationError? error) {
    if (error != null) {
      throw ValidationException(error);
    }
  }
}
