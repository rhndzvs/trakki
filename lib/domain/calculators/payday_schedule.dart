import 'dart:math' as math;

import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../models/paydays.dart';
import '../models/period_income.dart';
import '../models/transaction.dart';

/// One payday of one income source.
class Payday {
  const Payday({
    required this.source,
    required this.date,
    required this.expected,
  });

  final IncomeSource source;

  /// Calendar day only (`DateOnly`).
  final DateTime date;

  /// What the budget expects from this payday. Null for a per-day source
  /// whose workdays are not entered yet.
  final Money? expected;
}

/// When every income source pays, and which paydays are still open (PRD
/// 6.18). Always worked out, never stored.
///
/// A period never asks for more pay than it has paydays: pay received for a
/// day that is no longer a payday still uses one up. So moving a payday
/// after being paid does not ask again.
class PaydaySchedule {
  /// Pass every live source (archived ones too), entry, received pay, and
  /// answer.
  PaydaySchedule({
    required this.sources,
    required this.entries,
    required this.pay,
    required this.answers,
    required this.startDay,
    required this.today,
  }) {
    for (final e in entries) {
      (_entries[e.incomeSourceId] ??= []).add(e);
    }
    for (final t in pay) {
      if (t.isPay) {
        (_pay[t.incomeSourceId!] ??= []).add(t);
      }
    }
    for (final a in answers) {
      _answers[(a.incomeSourceId, a.payday)] = a;
    }
  }

  final List<IncomeSource> sources;
  final List<PeriodIncome> entries;
  final List<Transaction> pay;
  final List<PaydayAnswer> answers;

  /// The day of the month a period starts on.
  final int startDay;
  final DateTime today;

  final Map<String, List<PeriodIncome>> _entries = {};
  final Map<String, List<Transaction>> _pay = {};
  final Map<(String, DateTime), PaydayAnswer> _answers = {};

  late final BudgetPeriod _current = BudgetPeriod.containing(today, startDay);

  /// The payday dates in [period], earliest first. Every day of the month is
  /// in a period exactly once, and one past the month's end is its last day.
  static List<DateTime> datesIn(BudgetPeriod period, Paydays paydays) =>
      [for (final day in paydays.days) _dateIn(period, day)]..sort();

  static DateTime _dateIn(BudgetPeriod period, int day) {
    final start = period.start;
    // A period starts on day 28 or earlier, so a day before its start is in
    // the next month and always exists there.
    final month = day >= start.day ? start.month : start.month + 1;
    final lastDay = DateTime.utc(start.year, month + 1, 0).day;
    return DateTime.utc(start.year, month, math.min(day, lastDay));
  }

  /// Whether [date] is one of the source's paydays.
  static bool isPayday(IncomeSource source, DateTime date, int startDay) =>
      datesIn(
        BudgetPeriod.containing(date, startDay),
        source.paydays,
      ).contains(date);

  /// Whether [account] was added or corrected on or after [receivedOn], so
  /// the amount the user typed may already have the pay in it.
  static bool mayAlreadyInclude(
    Account account,
    List<AccountCorrection> corrections,
    DateTime receivedOn,
  ) {
    bool onOrAfter(DateTime? day) => day != null && !day.isBefore(receivedOn);
    return onOrAfter(account.addedOn) ||
        corrections.any(
          (c) => c.accountId == account.id && onOrAfter(c.occurredOn),
        );
  }

  /// The source's pay in the period [key]. A period that was never opened
  /// has no entry yet, so this gives what it would get: a copy of the latest
  /// earlier one, else the source's own pay
  /// (`PeriodIncomeRepository.ensurePeriod`).
  PeriodIncome entryFor(IncomeSource source, String key) {
    PeriodIncome? latest;
    for (final e in _entries[source.id] ?? const <PeriodIncome>[]) {
      if (e.periodKey == key) {
        return e;
      }
      if (e.periodKey.compareTo(key) < 0 &&
          (latest == null || latest.periodKey.compareTo(e.periodKey) < 0)) {
        latest = e;
      }
    }
    return PeriodIncome(
      id: '',
      periodKey: key,
      incomeSourceId: source.id,
      amount: latest?.amount ?? source.amount,
      timesPaid: latest?.timesPaid ?? source.paydays.timesPaid,
    );
  }

  /// What the budget expects from the source in today's period. Null for a
  /// per-day source without workdays.
  Money? expectedNow(IncomeSource source) =>
      _expected(source, _current.key, index: 0, count: 1);

  /// What the budget expects on [date], received or not. Null when it is not
  /// one of the source's paydays.
  Money? expectedOn(IncomeSource source, DateTime date) {
    final period = BudgetPeriod.containing(date, startDay);
    final dates = datesIn(period, source.paydays);
    final index = dates.indexOf(date);
    return index < 0
        ? null
        : _expected(source, period.key, index: index, count: dates.length);
  }

  /// The expected pay of payday [index] of [count] in the period [key]. The
  /// shares always add up to the period's expected income.
  Money? _expected(
    IncomeSource source,
    String key, {
    required int index,
    required int count,
  }) {
    final entry = entryFor(source, key);
    // The first payday gets what cannot be split evenly.
    int share(int total) =>
        total ~/ count + (index < total.remainder(count) ? 1 : 0);
    switch (source.payModel) {
      case PayModel.fixed:
        return Money(share(entry.amount.minor * entry.timesPaid));
      case PayModel.perDay:
        final units = entry.units;
        return units == null ? null : entry.amount.times(share(units));
    }
  }

  /// The paydays of [period] that no received pay has settled.
  List<Payday> _open(IncomeSource source, BudgetPeriod period) {
    if (!source.covers(period.key)) {
      return const [];
    }
    final dates = datesIn(period, source.paydays);
    final settled = <DateTime>{};
    var others = 0;
    for (final t in _pay[source.id] ?? const <Transaction>[]) {
      // Pay from before the source had paydays counts by its own date.
      final day = t.payday ?? t.occurredOn;
      if (dates.contains(t.payday)) {
        settled.add(day);
      } else if (period.contains(day)) {
        others++;
      }
    }
    return [
      for (final (i, date) in dates.indexed)
        if (!settled.contains(date))
          Payday(
            source: source,
            date: date,
            expected: _expected(
              source,
              period.key,
              index: i,
              count: dates.length,
            ),
          ),
    ].skip(others).toList();
  }

  /// The paydays the app should ask about, oldest first. With
  /// [includeHidden], also those the user answered "Not yet" to today.
  List<Payday> waiting({bool includeHidden = false}) {
    final result = [
      for (final source in sources) ..._waitingFor(source, includeHidden),
    ];
    // Sources come oldest first; a stable order for the same day needs id.
    result.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.source.id.compareTo(b.source.id);
    });
    return result;
  }

  Iterable<Payday> _waitingFor(IncomeSource source, bool includeHidden) sync* {
    final from = source.paydaysFrom;
    if (source.archived || !source.paydays.isSet || from == null) {
      return;
    }
    for (final period in _periodsFrom(
      BudgetPeriod.containing(from, startDay).key,
    )) {
      for (final payday in _open(source, period)) {
        final answer = _answers[(source.id, payday.date)];
        final hiddenOn = answer?.hiddenOn;
        final hidden = hiddenOn != null && !hiddenOn.isBefore(today);
        if (_reached(payday.date) &&
            !payday.date.isBefore(from) &&
            !(answer?.skipped ?? false) &&
            (includeHidden || !hidden) &&
            // Nothing is expected, so there is nothing to receive.
            !(payday.expected?.isZero ?? false)) {
          yield payday;
        }
      }
    }
  }

  bool _reached(DateTime date) => !date.isAfter(today);

  /// Periods from [key] to today's, no further back than the app can open.
  Iterable<BudgetPeriod> _periodsFrom(String key) sync* {
    final oldest = BudgetPeriod.addMonths(
      _current.key,
      -BudgetPeriod.maxPeriodsBack,
    );
    var next = key.compareTo(oldest) < 0 ? oldest : key;
    while (next.compareTo(_current.key) <= 0) {
      yield BudgetPeriod.fromKey(next, startDay);
      next = BudgetPeriod.nextKey(next);
    }
  }

  /// Whether deleting [received] makes the app ask about its payday again.
  bool asksAgainWithout(Transaction received) =>
      PaydaySchedule(
        sources: sources,
        entries: entries,
        pay: [
          for (final t in pay)
            if (t.id != received.id) t,
        ],
        answers: answers,
        startDay: startDay,
        today: today,
      ).waiting().any(
        (p) =>
            p.source.id == received.incomeSourceId && p.date == received.payday,
      );

  IncomeSource? sourceById(String? id) {
    for (final s in sources) {
      if (s.id == id) {
        return s;
      }
    }
    return null;
  }

  /// The paydays the user can log pay for by hand, oldest first: every
  /// waiting one, any other open one of this or the last period (also
  /// skipped, or from before the app asks), and the next one.
  List<Payday> choicesFor(IncomeSource source) {
    if (!source.paydays.isSet) {
      return const [];
    }
    final result = <DateTime, Payday>{
      for (final p in _waitingFor(source, true)) p.date: p,
      for (final period in [_current.previous(), _current])
        for (final p in _open(source, period))
          if (_reached(p.date)) p.date: p,
    };
    final upcoming = _next(source);
    if (upcoming != null) {
      result[upcoming.date] = upcoming;
    }
    return result.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  /// The first open payday after today, a year ahead at most.
  Payday? _next(IncomeSource source) {
    var period = _current;
    for (var i = 0; i <= 12; i++) {
      for (final p in _open(source, period)) {
        if (!_reached(p.date)) {
          return p;
        }
      }
      period = period.next();
    }
    return null;
  }

  /// The payday a hand-logged pay starts with: the oldest waiting one, else
  /// the next one.
  Payday? suggestedFor(IncomeSource source) {
    final choices = choicesFor(source);
    final asked = [for (final p in _waitingFor(source, true)) p.date];
    for (final p in choices) {
      if (asked.isEmpty ? !_reached(p.date) : p.date == asked.first) {
        return p;
      }
    }
    return choices.isEmpty ? null : choices.last;
  }

  /// The sources income can be logged from: active ones, and archived ones
  /// until the end of the period after their last, for a late final pay.
  List<IncomeSource> get payable => [
    for (final s in sources)
      if (!s.archived || _mayStillPay(s)) s,
  ];

  bool _mayStillPay(IncomeSource archived) {
    final last = archived.endsInPeriod;
    return last != null &&
        _current.key.compareTo(BudgetPeriod.nextKey(last)) <= 0 &&
        (!archived.paydays.isSet || choicesFor(archived).isNotEmpty);
  }
}
