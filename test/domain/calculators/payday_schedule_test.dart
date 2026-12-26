import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/payday_schedule.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/paydays.dart';
import 'package:trakki/domain/models/period_income.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

/// ₱7,000 each payday, asking from November 1 on.
IncomeSource salary(
  Paydays paydays, {
  String id = 'Salary',
  DateTime? from,
  bool archived = false,
  String? endsIn,
  String startsIn = '2026-01',
}) => fixedSource(id, 700000, archived: archived).copyWith(
  paydays: paydays,
  paydaysFrom: from ?? day(2026, 11, 1),
  startsInPeriod: startsIn,
  endsInPeriod: endsIn,
);

Transaction payFor(
  DateTime? payday, {
  String source = 'Salary',
  DateTime? on,
}) => income(
  700000,
  on ?? payday!,
).copyWith(incomeSourceId: source, payday: payday);

PaydaySchedule schedule(
  List<IncomeSource> sources, {
  required DateTime today,
  List<PeriodIncome> entries = const [],
  List<Transaction> pay = const [],
  List<PaydayAnswer> answers = const [],
  int startDay = 1,
}) => PaydaySchedule(
  sources: sources,
  entries: entries,
  pay: pay,
  answers: answers,
  startDay: startDay,
  today: today,
);

List<DateTime> datesOf(List<Payday> paydays) => [
  for (final p in paydays) p.date,
];

void main() {
  const midAndEnd = Paydays.twice(15, 30);

  group('payday dates', () {
    List<DateTime> dates(String key, int startDay, Paydays paydays) =>
        PaydaySchedule.datesIn(BudgetPeriod.fromKey(key, startDay), paydays);

    test('a day past the end of the month is its last day', () {
      expect(dates('2026-11', 1, const Paydays.once(31)), [day(2026, 11, 30)]);
      expect(dates('2026-12', 1, const Paydays.once(31)), [day(2026, 12, 31)]);
      expect(dates('2027-02', 1, const Paydays.once(29)), [day(2027, 2, 28)]);
      expect(dates('2028-02', 1, const Paydays.once(30)), [day(2028, 2, 29)]);
      expect(dates('2027-02', 1, midAndEnd), [
        day(2027, 2, 15),
        day(2027, 2, 28),
      ]);
    });

    test('a day before the start day falls in the next month', () {
      expect(dates('2026-11', 15, const Paydays.once(1)), [day(2026, 12, 1)]);
      expect(dates('2026-12', 15, const Paydays.once(1)), [day(2027, 1, 1)]);
      // Earliest first: the 30th comes before the next month's 10th.
      expect(dates('2026-11', 15, const Paydays.twice(10, 30)), [
        day(2026, 11, 30),
        day(2026, 12, 10),
      ]);
    });

    test('every payday of three years is in exactly one period', () {
      for (final startDay in [1, 3, 15, 28]) {
        for (final d in [1, 2, 15, 28, 29, 30, 31]) {
          final found = <DateTime>[];
          var key = '2026-01';
          for (var i = 0; i < 36; i++) {
            final period = BudgetPeriod.fromKey(key, startDay);
            final one = PaydaySchedule.datesIn(period, Paydays.once(d)).single;
            expect(period.contains(one), isTrue, reason: '$startDay $d $key');
            found.add(one);
            key = BudgetPeriod.nextKey(key);
          }
          for (var i = 1; i < found.length; i++) {
            final before = found[i - 1];
            final months =
                (found[i].year - before.year) * 12 +
                found[i].month -
                before.month;
            expect(months, 1, reason: '$startDay $d after $before');
          }
        }
      }
    });
  });

  group('waiting', () {
    test('from the payday on, until it is received', () {
      final source = salary(midAndEnd);
      List<DateTime> on(DateTime today, [List<Transaction> pay = const []]) =>
          datesOf(schedule([source], today: today, pay: pay).waiting());

      expect(on(day(2026, 11, 14)), isEmpty);
      expect(on(day(2026, 11, 15)), [day(2026, 11, 15)]);
      expect(on(day(2026, 11, 29)), [day(2026, 11, 15)]);
      expect(on(day(2026, 11, 30)), [day(2026, 11, 15), day(2026, 11, 30)]);
      expect(on(day(2026, 11, 30), [payFor(day(2026, 11, 15))]), [
        day(2026, 11, 30),
      ]);
    });

    test('pay received early never asks, in either month', () {
      final early = payFor(day(2026, 12, 1), on: day(2026, 11, 28));
      final s = schedule(
        [salary(const Paydays.once(1))],
        today: day(2026, 12, 5),
        pay: [payFor(day(2026, 11, 1)), early],
      );
      expect(s.waiting(), isEmpty);
      // January's is next, and still asks when it comes.
      expect(datesOf(s.choicesFor(s.sources.single)), [day(2027, 1, 1)]);
    });

    test('never for a payday before the app was told about it', () {
      final source = salary(midAndEnd, from: day(2026, 11, 16));
      expect(datesOf(schedule([source], today: day(2026, 11, 30)).waiting()), [
        day(2026, 11, 30),
      ]);
      // The very day it was set does ask.
      final today = salary(midAndEnd, from: day(2026, 11, 15));
      expect(datesOf(schedule([today], today: day(2026, 11, 15)).waiting()), [
        day(2026, 11, 15),
      ]);
    });

    test('several missed ones, oldest first, across sources and years', () {
      final waiting = schedule([
        salary(const Paydays.once(20), id: 'B'),
        salary(const Paydays.once(20), id: 'A'),
        salary(const Paydays.once(31), id: 'C'),
      ], today: day(2027, 1, 20)).waiting();
      expect(
        [for (final p in waiting) (p.source.id, p.date)],
        [
          ('A', day(2026, 11, 20)),
          ('B', day(2026, 11, 20)),
          ('C', day(2026, 11, 30)),
          ('A', day(2026, 12, 20)),
          ('B', day(2026, 12, 20)),
          ('C', day(2026, 12, 31)),
          ('A', day(2027, 1, 20)),
          ('B', day(2027, 1, 20)),
        ],
      );
    });

    test('"Not yet" hides it for that day only; "Skip" for good', () {
      PaydayAnswer answer({DateTime? hiddenOn, bool skipped = false}) =>
          PaydayAnswer(
            id: 'a',
            incomeSourceId: 'Salary',
            payday: day(2026, 11, 15),
            hiddenOn: hiddenOn,
            skipped: skipped,
          );
      PaydaySchedule on(DateTime today, PaydayAnswer a) => schedule(
        [salary(const Paydays.once(15))],
        today: today,
        answers: [a],
      );

      final notYet = answer(hiddenOn: day(2026, 11, 16));
      expect(on(day(2026, 11, 16), notYet).waiting(), isEmpty);
      expect(
        on(day(2026, 11, 16), notYet).waiting(includeHidden: true),
        hasLength(1),
      );
      expect(on(day(2026, 11, 17), notYet).waiting(), hasLength(1));

      final skipped = on(day(2026, 11, 30), answer(skipped: true));
      expect(skipped.waiting(includeHidden: true), isEmpty);
      // It can still be received by hand, like one from last month that the
      // app never asked about.
      expect(datesOf(skipped.choicesFor(skipped.sources.single)), [
        day(2026, 10, 15),
        day(2026, 11, 15),
        day(2026, 12, 15),
      ]);
    });

    test('no set date, or archived: never', () {
      expect(
        schedule([salary(Paydays.none)], today: day(2026, 11, 30)).waiting(),
        isEmpty,
      );
      final archived = salary(midAndEnd, archived: true, endsIn: '2026-11');
      expect(schedule([archived], today: day(2026, 11, 30)).waiting(), isEmpty);
    });

    test('a changed payday never asks for more pay than the month has', () {
      // Received on the 15th, then moved to the 20th.
      final moved = salary(const Paydays.once(20), from: day(2026, 11, 16));
      final pay = [payFor(day(2026, 11, 15))];
      expect(
        schedule([moved], today: day(2026, 11, 25), pay: pay).waiting(),
        isEmpty,
      );
      expect(
        datesOf(
          schedule([moved], today: day(2026, 12, 25), pay: pay).waiting(),
        ),
        [day(2026, 12, 20)],
      );
      // One received, then twice a month: one is left.
      final twice = salary(midAndEnd, from: day(2026, 11, 16));
      expect(
        datesOf(
          schedule(
            [twice],
            today: day(2026, 11, 30),
            pay: [payFor(day(2026, 11, 10))],
          ).waiting(),
        ),
        [day(2026, 11, 30)],
      );
    });

    test('moving the start of the month never asks for received pay', () {
      final source = salary(midAndEnd);
      final pay = [payFor(day(2026, 11, 15)), payFor(day(2026, 11, 30))];
      for (var startDay = 1; startDay <= 28; startDay++) {
        expect(
          schedule(
            [source],
            today: day(2026, 12, 5),
            pay: pay,
            startDay: startDay,
          ).waiting(),
          isEmpty,
          reason: 'start day $startDay',
        );
      }
    });

    test('nothing expected, nothing to ask', () {
      final zero = incomeRow('Salary', amountMinor: 0);
      expect(
        schedule(
          [salary(const Paydays.once(15))],
          today: day(2026, 11, 20),
          entries: [zero],
        ).waiting(),
        isEmpty,
      );
    });
  });

  group('the expected amount', () {
    List<int?> amounts(IncomeSource source, PeriodIncome entry) => [
      for (final p in schedule(
        [source],
        today: day(2026, 11, 30),
        entries: [entry],
      ).waiting())
        p.expected?.minor,
    ];

    test('fixed: the amount of that month, each payday', () {
      final entry = incomeRow(
        'Salary',
        amountMinor: 650000,
      ).copyWith(timesPaid: 2);
      expect(amounts(salary(midAndEnd), entry), [650000, 650000]);
    });

    test('per day: the workdays are split, the first gets the extra one', () {
      final job = perDaySource(
        'Job',
        70000,
      ).copyWith(paydays: midAndEnd, paydaysFrom: day(2026, 11, 1));
      PeriodIncome worked(int? units) =>
          incomeRow('Job', amountMinor: 70000, units: units);
      expect(amounts(job, worked(21)), [770000, 700000]);
      expect(amounts(job, worked(20)), [700000, 700000]);
      expect(amounts(job, worked(1)), [70000]);
      expect(amounts(job, worked(null)), [null, null]);
      expect(amounts(job, worked(0)), isEmpty);
    });

    test('a count that does not match the month still adds up to it', () {
      // The month was paid once, and the source is now paid twice.
      final entry = incomeRow('Salary', amountMinor: 1400001);
      expect(amounts(salary(midAndEnd), entry), [700001, 700000]);
    });

    test('a month that was never opened copies the one before', () {
      final s = schedule(
        [salary(const Paydays.once(15))],
        today: day(2026, 12, 20),
        entries: [incomeRow('Salary', amountMinor: 650000)],
      );
      expect(s.waiting().last.expected, const Money(650000));
    });
  });

  group('by hand', () {
    test('starts with the oldest waiting payday, else the next one', () {
      final source = salary(midAndEnd);
      DateTime? suggested(DateTime today, [List<Transaction> pay = const []]) =>
          schedule([source], today: today, pay: pay).suggestedFor(source)?.date;

      expect(suggested(day(2026, 11, 30)), day(2026, 11, 15));
      expect(suggested(day(2026, 11, 10)), day(2026, 11, 15));
      expect(
        suggested(day(2026, 11, 20), [payFor(day(2026, 11, 15))]),
        day(2026, 11, 30),
      );
    });

    test('an archived source is offered until the end of the next month', () {
      final left = salary(midAndEnd, archived: true, endsIn: '2026-11');
      bool offered(DateTime today, [List<Transaction> pay = const []]) =>
          schedule([left], today: today, pay: pay).payable.isNotEmpty;

      expect(offered(day(2026, 12, 31)), isTrue);
      expect(offered(day(2027, 1, 1)), isFalse);
      expect(
        offered(day(2026, 12, 5), [
          payFor(day(2026, 11, 15)),
          payFor(day(2026, 11, 30)),
        ]),
        isFalse,
      );
    });

    test('no set date: offered, with no payday to pick', () {
      final source = salary(Paydays.none);
      final s = schedule([source], today: day(2026, 11, 20));
      expect(s.payable, [source]);
      expect(s.choicesFor(source), isEmpty);
      expect(s.expectedNow(source), const Money(700000));
    });
  });

  group('undoing pay', () {
    final received = payFor(day(2026, 11, 15));

    bool asksAgain(IncomeSource source, [Transaction? pay]) {
      final t = pay ?? received;
      return schedule(
        [source],
        today: day(2026, 11, 20),
        pay: [t],
      ).asksAgainWithout(t);
    }

    test('asks again when the payday is still one the app asks about', () {
      expect(asksAgain(salary(midAndEnd)), isTrue);
    });

    test('does not for early pay, another day, no date, or an archived '
        'source', () {
      final early = payFor(day(2026, 11, 30), on: day(2026, 11, 20));
      expect(asksAgain(salary(midAndEnd), early), isFalse);
      expect(asksAgain(salary(const Paydays.once(10))), isFalse);
      expect(
        asksAgain(salary(Paydays.none), payFor(null, on: day(2026, 11, 15))),
        isFalse,
      );
      expect(
        asksAgain(salary(midAndEnd, archived: true, endsIn: '2026-11')),
        isFalse,
      );
      expect(asksAgain(salary(midAndEnd, from: day(2026, 11, 16))), isFalse);
    });
  });

  test('an account may already include pay from the day it was added or '
      'corrected', () {
    final on = day(2026, 11, 15);
    Account added(DateTime d) => Account(
      id: 'GCash',
      name: 'GCash',
      iconKey: AccountIconKeys.wallet,
      openingAmount: Money.zero,
      addedOn: d,
    );
    bool may(Account a, [List<AccountCorrection> corrections = const []]) =>
        PaydaySchedule.mayAlreadyInclude(a, corrections, on);

    expect(may(added(day(2026, 11, 14))), isFalse);
    expect(may(added(on)), isTrue);
    expect(may(added(day(2026, 11, 20))), isTrue);

    final old = added(day(2026, 1, 1));
    expect(may(old, [correction('GCash', 5, day(2026, 11, 14))]), isFalse);
    expect(may(old, [correction('GCash', 5, on)]), isTrue);
    expect(may(old, [correction('Cash', 5, on)]), isFalse);
  });
}
