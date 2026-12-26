import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/validators/account_validator.dart';

void main() {
  AccountValidationError? check({
    String name = 'Cash',
    String iconKey = AccountIconKeys.wallet,
    Money? amount = const Money(100),
  }) => AccountValidator.check(name: name, iconKey: iconKey, amount: amount);

  test('a name, a known icon, and an amount are valid', () {
    expect(check(), isNull);
  });

  test('a name is 1 to 30 characters once trimmed', () {
    expect(check(name: '   '), AccountValidationError.nameEmpty);
    expect(check(name: ' ${'x' * 30} '), isNull);
    expect(check(name: 'x' * 31), AccountValidationError.nameTooLong);
  });

  test('an amount can be zero, but not missing or below zero', () {
    expect(check(amount: Money.zero), isNull);
    expect(check(amount: null), AccountValidationError.amountInvalid);
    expect(
      check(amount: const Money(-1)),
      AccountValidationError.amountInvalid,
    );
  });

  test('an unknown icon is refused', () {
    expect(check(iconKey: 'rocket'), AccountValidationError.unknownIcon);
  });
}
