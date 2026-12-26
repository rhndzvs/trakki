import '../../core/money/money.dart';

/// Icon keys an account can use, saved in the database. Mapping them to real
/// icons happens in the UI layer.
abstract final class AccountIconKeys {
  static const String wallet = 'wallet';
  static const String money = 'money';
  static const String bank = 'bank';
  static const String deviceMobile = 'deviceMobile';
  static const String creditCard = 'creditCard';
  static const String piggyBank = 'piggyBank';

  static const List<String> all = [
    wallet,
    money,
    bank,
    deviceMobile,
    creditCard,
    piggyBank,
  ];
}

/// A place the user keeps money, such as Cash or a bank. Typed in by hand,
/// never connected to a bank.
///
/// It has no current amount: that is always worked out (`AccountBalances`).
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.openingAmount,
    this.archived = false,
    this.addedOn,
  });

  final String id;
  final String name;

  /// The phone's calendar day it was added. [openingAmount] is what it held
  /// then.
  final DateTime? addedOn;

  /// One of [AccountIconKeys].
  final String iconKey;

  /// The amount typed when the account was added.
  final Money openingAmount;
  final bool archived;
}

/// One time the user corrected an account's amount.
class AccountCorrection {
  const AccountCorrection({
    required this.id,
    required this.accountId,
    required this.amount,
    required this.occurredOn,
  });

  final String id;
  final String accountId;

  /// The difference it made, up or down. Never zero.
  final Money amount;

  /// Calendar day only (`DateOnly`).
  final DateTime occurredOn;
}
