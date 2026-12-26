import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/account_balances.dart';
import 'package:trakki/domain/calculators/last_used_account.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

final cash = account('Cash', 100000);
final gcash = account('GCash', 50000);

/// `nov` is Nov 3 to Dec 2, 2026.
AccountBalances of(
  List<Account> accounts, {
  List<AccountCorrection> corrections = const [],
  List<Transaction> transactions = const [],
}) => AccountBalances.from(
  accounts: accounts,
  corrections: corrections,
  transactions: transactions,
  period: nov,
);

void main() {
  final on = day(2026, 11, 10);

  test('starts at the typed amount, with no change this period', () {
    final b = of([cash, gcash]);
    expect(b.all.map((a) => a.amount.minor), [100000, 50000]);
    expect(b.total, const Money(150000));
    expect(b.change, Money.zero);
  });

  test('income adds, expenses take away, corrections go both ways', () {
    final b = of(
      [cash, gcash],
      corrections: [
        correction('Cash', -2500, on),
        correction('GCash', 1000, on),
      ],
      transactions: [
        income(20000, on, accountId: 'GCash'),
        expense('Wants', 35001, on, accountId: 'Cash'),
      ],
    );
    expect(b.all.map((a) => a.amount.minor), [62499, 71000]);
    expect(b.all.map((a) => a.change.minor), [-37501, 21000]);
    expect(b.total, const Money(133499));
    expect(b.change, const Money(-16501));
  });

  test('a transaction with no account moves nothing', () {
    final b = of(
      [cash],
      transactions: [
        expense('Wants', 35000, on),
        expense('Savings', 90000, on),
        income(99999, on),
      ],
    );
    expect(b.total, const Money(100000));
    expect(b.change, Money.zero);
  });

  test('one for an account that is not there is ignored', () {
    final b = of(
      [cash],
      transactions: [expense('Wants', 1, on, accountId: 'gone')],
    );
    expect(b.total, const Money(100000));
  });

  test('earlier periods stay in the amount but not in the change', () {
    final b = of(
      [cash],
      corrections: [correction('Cash', 700, day(2026, 10, 1))],
      transactions: [
        expense('Wants', 1000, day(2026, 11, 2), accountId: 'Cash'),
        expense('Wants', 20, day(2026, 11, 3), accountId: 'Cash'),
        expense('Wants', 3, day(2026, 12, 2), accountId: 'Cash'),
      ],
    );
    expect(b.total, const Money(100000 + 700 - 1000 - 20 - 3));
    // Nov 3 and Dec 2, the first and last day.
    expect(b.change, const Money(-23));
  });

  test('an archived account is out of the total and the change, and keeps '
      'its own amount', () {
    final old = account('Old', 40000, archived: true);
    final b = of(
      [cash, old],
      transactions: [expense('Wants', 500, on, accountId: 'Old')],
    );
    expect(b.total, const Money(100000));
    expect(b.change, Money.zero);
    expect(b.archived.single.amount, const Money(39500));
    expect(b.active.single.account.id, 'Cash');
  });

  test('an account can go below zero', () {
    final b = of(
      [cash, gcash],
      transactions: [expense('Wants', 100001, on, accountId: 'Cash')],
    );
    expect(b.all.first.amount, const Money(-1));
    expect(b.total, const Money(49999));
  });

  test('no accounts: nothing, and a zero total', () {
    expect(of([]).all, isEmpty);
    expect(of([]).total, Money.zero);
  });

  group('last account used', () {
    String? last(List<Account> accounts, List<String?> newestFirst) =>
        LastUsedAccount.idFrom(
          accounts: accounts,
          logged: [
            for (final id in newestFirst)
              expense('Wants', 100, on, accountId: id),
          ],
        );

    test('is the newest one logged', () {
      expect(last([cash, gcash], ['GCash', 'Cash']), 'GCash');
    });

    test('skips an archived account', () {
      final old = account('Old', 0, archived: true);
      expect(last([cash, gcash, old], ['Old', 'GCash']), 'GCash');
    });

    test('falls back to the oldest active account', () {
      final old = account('Old', 0, archived: true);
      expect(last([old, cash, gcash], []), 'Cash');
      expect(last([old, cash, gcash], ['Old']), 'Cash');
    });

    test('is null with no active account', () {
      expect(last([], []), isNull);
      expect(last([account('Old', 0, archived: true)], ['Old']), isNull);
    });
  });
}
