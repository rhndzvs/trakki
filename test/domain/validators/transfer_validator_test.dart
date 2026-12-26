import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/validators/transfer_validator.dart';

import '../calculators/test_fixtures.dart';

void main() {
  final today = day(2026, 11, 20);
  final cash = account('Cash', 0);
  final gcash = account('GCash', 0);
  final old = account('Old', 0, archived: true);

  TransferValidationError? check({
    Money? amount = const Money(1),
    Account? from,
    Account? to,
    String? fromId,
    String? toId,
    DateTime? on,
    Set<String> keep = const {},
  }) => TransferValidator.check(
    amount: amount,
    fromId: fromId ?? from?.id,
    toId: toId ?? to?.id,
    from: from,
    to: to,
    occurredOn: on ?? today,
    today: today,
    keepAccountIds: keep,
  );

  test('one centavo between two accounts today is fine, whatever they '
      'hold', () {
    expect(check(from: cash, to: gcash), isNull);
  });

  test('the amount is more than zero', () {
    for (final amount in [null, Money.zero, const Money(-1)]) {
      expect(
        check(amount: amount, from: cash, to: gcash),
        TransferValidationError.amountNotPositive,
      );
    }
  });

  test('both accounts are chosen, and differ', () {
    expect(check(from: cash), TransferValidationError.accountMissing);
    expect(check(to: cash), TransferValidationError.accountMissing);
    expect(check(from: cash, to: cash), TransferValidationError.sameAccount);
  });

  test('both accounts exist', () {
    expect(
      check(from: cash, toId: 'gone'),
      TransferValidationError.accountNotFound,
    );
    expect(
      check(fromId: 'gone', to: cash),
      TransferValidationError.accountNotFound,
    );
  });

  test('an archived account only when the transfer already has it', () {
    expect(check(from: cash, to: old), TransferValidationError.archivedAccount);
    expect(
      check(from: old, to: cash, keep: {'Cash', 'GCash'}),
      TransferValidationError.archivedAccount,
    );
    expect(check(from: old, to: cash, keep: {'Cash', 'Old'}), isNull);
  });

  test('today or earlier', () {
    expect(
      check(from: cash, to: gcash, on: day(2026, 11, 21)),
      TransferValidationError.futureDate,
    );
    expect(check(from: cash, to: gcash, on: day(2025, 1, 1)), isNull);
  });
}
