import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/budget_period.dart';
import '../models/paydays.dart';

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

  /// A payday is outside 1 to 31.
  paydayOutOfRange,

  /// Two paydays that are the same, or could be in a short month.
  paydaysTooClose,

  /// The account does not exist, or is archived and newly chosen.
  accountNotAvailable,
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

  static IncomeValidationError? paydays(Paydays paydays) {
    final Paydays(:first, :second) = paydays;
    if (paydays.days.any((d) => d < Paydays.minDay || d > Paydays.maxDay)) {
      return IncomeValidationError.paydayOutOfRange;
    }
    if (second != null &&
        (first == null || first >= second || first > Paydays.maxFirstOfTwo)) {
      return IncomeValidationError.paydaysTooClose;
    }
    return null;
  }

  static IncomeValidationError? amount(Money? amount) =>
      amount == null || !amount.isPositive
      ? IncomeValidationError.amountNotPositive
      : null;

  /// [account] is the one with [accountId], looked up by the caller.
  /// [keepAccountId] is what an edited source already has: it may stay even
  /// if it has been archived since.
  static IncomeValidationError? account(
    String? accountId,
    Account? account, {
    String? keepAccountId,
  }) =>
      accountId == null ||
          (account != null &&
              account.id == accountId &&
              (!account.archived || accountId == keepAccountId))
      ? null
      : IncomeValidationError.accountNotAvailable;

  /// The first broken rule for a new source, in field order, or null when
  /// it can be saved. [currentKey] is today's period.
  static IncomeValidationError? check({
    required String name,
    required Money? amount,
    required String startsInPeriod,
    required String currentKey,
    Paydays paydays = Paydays.none,
  }) {
    final nameError = IncomeValidator.name(name);
    if (nameError != null) {
      return nameError;
    }
    final payError =
        IncomeValidator.paydays(paydays) ?? IncomeValidator.amount(amount);
    if (payError != null) {
      return payError;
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
