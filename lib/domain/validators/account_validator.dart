import '../../core/money/money.dart';
import '../models/account.dart';

enum AccountValidationError {
  nameEmpty,
  nameTooLong,
  unknownIcon,

  /// No amount, or one below zero. Zero is fine: an account can be empty.
  amountInvalid,
}

class AccountValidationException implements Exception {
  const AccountValidationException(this.error);

  final AccountValidationError error;

  @override
  String toString() => 'AccountValidationException(${error.name})';
}

/// Rules for accounts (ARCHITECTURE.md section 11).
abstract final class AccountValidator {
  static const int maxNameLength = 30;

  static AccountValidationError? name(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return AccountValidationError.nameEmpty;
    }
    return trimmed.length > maxNameLength
        ? AccountValidationError.nameTooLong
        : null;
  }

  static AccountValidationError? amount(Money? amount) =>
      amount == null || amount.isNegative
      ? AccountValidationError.amountInvalid
      : null;

  /// The first broken rule, in field order, or null.
  static AccountValidationError? check({
    required String name,
    required String iconKey,
    required Money? amount,
  }) =>
      AccountValidator.name(name) ??
      (AccountIconKeys.all.contains(iconKey)
          ? null
          : AccountValidationError.unknownIcon) ??
      AccountValidator.amount(amount);
}
