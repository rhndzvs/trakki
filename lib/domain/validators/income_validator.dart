import '../../core/money/money.dart';
import '../models/budget_period.dart';

enum IncomeValidationError {
  nameEmpty,
  nameTooLong,

  /// The amount (fixed amount or daily rate) must be more than zero.
  amountNotPositive,

  /// A source cannot start in a period after today's.
  startInFuture,

  /// A source cannot start more than [BudgetPeriod.maxPeriodsBack] periods
  /// before today's, the oldest period the app lets the user open.
  startTooFarBack,
}

class IncomeValidationException implements Exception {
  const IncomeValidationException(this.error);

  final IncomeValidationError error;

  @override
  String toString() => 'IncomeValidationException(${error.name})';
}

/// Rules for income sources (ARCHITECTURE.md section 11).
abstract final class IncomeValidator {
  static const int maxNameLength = 30;

  static IncomeValidationError? name(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return IncomeValidationError.nameEmpty;
    }
    if (trimmed.length > maxNameLength) {
      return IncomeValidationError.nameTooLong;
    }
    return null;
  }

  /// [name] cut to [maxNameLength], for a backup made before setup checked
  /// the length. A name that fits comes back unchanged. The cut is between
  /// whole characters, so it never leaves half of an emoji's two units.
  static String shortenName(String name) {
    final trimmed = name.trim();
    if (trimmed.length <= maxNameLength) {
      return name;
    }
    final kept = StringBuffer();
    for (final rune in trimmed.runes) {
      final character = String.fromCharCode(rune);
      if (kept.length + character.length > maxNameLength) {
        break;
      }
      kept.write(character);
    }
    return kept.toString().trimRight();
  }

  /// The first broken rule for a new source, in field order, or null when
  /// it can be saved. [currentKey] is today's period.
  static IncomeValidationError? check({
    required String name,
    required Money? amount,
    required String startsInPeriod,
    required String currentKey,
  }) {
    final nameError = IncomeValidator.name(name);
    if (nameError != null) {
      return nameError;
    }
    if (amount == null || !amount.isPositive) {
      return IncomeValidationError.amountNotPositive;
    }
    final back = BudgetPeriod.monthsBetween(startsInPeriod, currentKey);
    if (back < 0) {
      return IncomeValidationError.startInFuture;
    }
    if (back > BudgetPeriod.maxPeriodsBack) {
      return IncomeValidationError.startTooFarBack;
    }
    return null;
  }
}
