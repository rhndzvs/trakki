import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/account_balances.dart';
import 'package:trakki/domain/calculators/last_used_account.dart';
import 'package:trakki/domain/calculators/transfer_preview.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/models/transfer.dart';

import 'test_fixtures.dart';

final cash = account('Cash', 100000);
final gcash = account('GCash', 50000);

/// `nov` is Nov 3 to Dec 2, 2026.
AccountBalances of(
  List<Account> accounts, {
  List<AccountCorrection> corrections = const [],
  List<Transaction> transactions = const [],
  List<Transfer> transfers = const [],
}) => AccountBalances.from(
  accounts: accounts,
  corrections: corrections,
  transactions: transactions,
  transfers: transfers,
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

  group('transfers', () {
    test('move the amounts and never the total or the change', () {
      final b = of(
        [cash, gcash],
        transfers: [
          transfer('GCash', 'Cash', 70001, on),
          transfer('Cash', 'GCash', 1, day(2026, 10, 1)),
        ],
      );
      expect(b.all.map((a) => a.amount.minor), [170000, -20000]);
      expect(b.total, const Money(150000));
      expect(b.all.map((a) => a.change), [Money.zero, Money.zero]);
    });

    test('with one side archived, the total loses that money but the '
        'change stays zero', () {
      final old = account('Old', 0, archived: true);
      final b = of(
        [cash, old],
        transfers: [transfer('Cash', 'Old', 30000, on)],
      );
      expect(b.total, const Money(70000));
      expect(b.archived.single.amount, const Money(30000));
      expect(b.change, Money.zero);
    });
  });

  group('below zero after a transfer', () {
    List<(String, int)> after(
      AccountBalances balances,
      String? from,
      String? to,
      int? minor, {
      Transfer? existing,
    }) => [
      for (final a in TransferPreview.belowZero(
        balances: balances,
        draft: TransferDraft(
          fromId: from,
          toId: to,
          amount: minor == null ? null : Money(minor),
          occurredOn: on,
        ),
        existing: existing,
      ))
        (a.account.id, a.amount.minor),
    ];

    test('a new one: only when it takes more than there is', () {
      final b = of([cash, gcash]);
      expect(after(b, 'GCash', 'Cash', 50000), isEmpty);
      expect(after(b, 'GCash', 'Cash', 70000), [('GCash', -20000)]);
      // The To account does not have to be chosen yet.
      expect(after(b, 'GCash', null, 70000), [('GCash', -20000)]);
      expect(after(b, 'GCash', 'Cash', null), isEmpty);
    });

    test('money into an account that stays below zero is no warning', () {
      final b = of([cash, account('Low', -9000)]);
      expect(after(b, 'Cash', 'Low', 1000), isEmpty);
    });

    test('editing takes the old transfer out first', () {
      final saved = transfer('GCash', 'Cash', 40000, on);
      final b = of([cash, gcash], transfers: [saved]);
      // GCash holds 10000 now, and 50000 without the transfer.
      expect(after(b, 'GCash', 'Cash', 50000, existing: saved), isEmpty);
      expect(after(b, 'GCash', 'Cash', 50001, existing: saved), [
        ('GCash', -1),
      ]);
    });

    test('lowering a transfer can put the To account below zero', () {
      final empty = account('Bank', 0);
      final saved = transfer('Cash', 'Bank', 30000, on);
      final b = of(
        [cash, empty],
        transactions: [expense('Wants', 25000, on, accountId: 'Bank')],
        transfers: [saved],
      );
      expect(after(b, 'Cash', 'Bank', 20000, existing: saved), [
        ('Bank', -5000),
      ]);
    });

    test('turning a transfer around counts both ways', () {
      final saved = transfer('GCash', 'Cash', 40000, on);
      final b = of([cash, gcash], transfers: [saved]);
      expect(after(b, 'Cash', 'GCash', 100001, existing: saved), [
        ('Cash', -1),
      ]);
    });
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

    test('received pay does not count', () {
      final pay = income(
        700000,
        on,
        accountId: 'GCash',
      ).copyWith(incomeSourceId: 'Job');
      expect(
        LastUsedAccount.idFrom(
          accounts: [gcash, cash],
          logged: [
            pay,
            expense('Wants', 100, on, accountId: 'Cash'),
          ],
        ),
        'Cash',
      );
    });

    test('is null with no active account', () {
      expect(last([], []), isNull);
      expect(last([account('Old', 0, archived: true)], ['Old']), isNull);
    });
  });
}
