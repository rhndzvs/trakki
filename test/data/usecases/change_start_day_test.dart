import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/calculators/period_summary.dart';
import 'package:trakki/domain/calculators/period_summary_calculator.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/period_income.dart';
import 'package:trakki/domain/repositories/period_income_repository.dart';
import 'package:trakki/domain/usecases/change_start_day.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/domain/usecases/income_actions.dart';

import '../../support/intern_template.dart';
import '../test_harness.dart';

/// Real repository whose last step fails after doing its work.
class _FailingPeriodIncome implements PeriodIncomeRepository {
  _FailingPeriodIncome(this._inner);

  final PeriodIncomeRepository _inner;

  @override
  Future<({List<PeriodIncome> removed, List<PeriodIncome> kept})>
  removeUnusedAfter(String periodKey) async {
    await _inner.removeUnusedAfter(periodKey);
    throw StateError('disk full');
  }

  @override
  Future<List<PeriodIncome>> ensurePeriod(String periodKey) =>
      _inner.ensurePeriod(periodKey);

  @override
  Future<List<PeriodIncome>> ensureSource(
    String incomeSourceId, {
    required String fromKey,
    required String toKey,
  }) => _inner.ensureSource(incomeSourceId, fromKey: fromKey, toKey: toKey);

  @override
  Stream<List<PeriodIncome>> watchForPeriod(String periodKey) =>
      _inner.watchForPeriod(periodKey);

  @override
  Stream<List<PeriodIncome>> watchInKeyRange(String fromKey, String toKey) =>
      _inner.watchInKeyRange(fromKey, toKey);

  @override
  Stream<List<PeriodIncome>> watchAll() => _inner.watchAll();

  @override
  Future<PeriodIncome> setFixedPay(
    String k,
    String id, {
    required Money amount,
    required int timesPaid,
  }) => _inner.setFixedPay(k, id, amount: amount, timesPaid: timesPaid);

  @override
  Stream<String?> watchEarliestKey() => _inner.watchEarliestKey();

  @override
  Future<PeriodIncome> setAmount(String k, String id, Money amount) =>
      _inner.setAmount(k, id, amount);

  @override
  Future<PeriodIncome> setUnits(String k, String id, int? units) =>
      _inner.setUnits(k, id, units);

  @override
  Future<void> remove(String k, String id) => _inner.remove(k, id);
}

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late ProviderContainer c;

  setUp(() {
    db = openTestDatabase();
    // Dec 16, 2026. With start day 3 today's period is 2026-12
    // (Dec 3 - Jan 2); with start day 20 it is 2026-11 (Nov 20 - Dec 19).
    clock = FakeClock(DateTime.utc(2026, 12, 16, 12));
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock.call),
      ],
    );
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<void> onboard({int day = 3, IncomeDraft? income}) =>
      c.read(finishOnboardingProvider)(
        OnboardingChoices(
          currencyCode: 'PHP',
          periodStartDay: day,
          template: internTemplate,
          income: income,
        ),
      );

  Future<IncomeSource> onlySource() async =>
      (await c.read(incomeSourceRepositoryProvider).watchAll().first).single;

  Future<IncomeSource> addSource({
    String name = 'Allowance',
    PayModel payModel = PayModel.fixed,
    Money amount = const Money(500000),
    required String start,
  }) => c
      .read(incomeActionsProvider)
      .add(
        IncomeSourceDraft(
          name: name,
          payModel: payModel,
          amount: amount,
          startsInPeriod: start,
        ),
      );

  /// What the Budget screen shows for [key]: it prepares the period first.
  Future<PeriodSummary> budget(String key, int startDay) async {
    await c.read(preparePeriodProvider)(key);
    return PeriodSummaryCalculator.calculate(
      period: BudgetPeriod.fromKey(key, startDay),
      today: clock(),
      categories: await c.read(categoryRepositoryProvider).watchAll().first,
      allocations: await c
          .read(allocationRepositoryProvider)
          .watchForPeriod(key)
          .first,
      sources: await c.read(incomeSourceRepositoryProvider).watchAll().first,
      periodIncomes: await c
          .read(periodIncomeRepositoryProvider)
          .watchForPeriod(key)
          .first,
      periodBudget: null,
      transactions: const [],
    );
  }

  Future<List<PeriodIncomeRow>> liveRows() async => [
    for (final r in await db.select(db.periodIncomeTable).get())
      if (r.deletedAt == null) r,
  ]..sort((a, b) => a.periodKey.compareTo(b.periodKey));

  Future<String> snapshot() async =>
      '${await db.select(db.appSettingsTable).get()}\n'
      '${await db.select(db.incomeSourcesTable).get()}\n'
      '${await db.select(db.periodIncomeTable).get()}';

  group('the bug: writing only the setting', () {
    test('loses this month\'s income and keeps stale workdays', () async {
      await onboard(
        income: const IncomeDraft(
          name: 'Internship',
          payModel: PayModel.perDay,
          amount: Money(70000),
        ),
      );
      final source = await onlySource();
      await c
          .read(periodIncomeRepositoryProvider)
          .setUnits('2026-12', source.id, 20);
      final before = await budget('2026-12', 3);
      expect(before.totalIncome, const Money(1400000));

      await c.read(settingsRepositoryProvider).update(periodStartDay: 20);

      // Today's period is now 2026-11, before the source's first period.
      final after = await budget('2026-11', 20);
      expect((await onlySource()).startsInPeriod, '2026-12');
      expect(after.incomeLines, isEmpty);
      expect(after.totalIncome, Money.zero);
      expect(after.totalAllocated, const Money(176000));
      expect(after.overAllocatedBy, const Money(176000));

      // On Dec 20, 2026-12 begins with the workdays typed for Dec 3 - Jan 2.
      clock.now = DateTime.utc(2026, 12, 20, 12);
      final dec20 = await budget('2026-12', 20);
      expect(dec20.totalIncome, const Money(1400000));
      expect(dec20.incomeLines.single.entry!.units, 20);
    });
  });

  group('ChangeStartDay', () {
    test('a source that started in the old key counts this month', () async {
      await onboard();
      // ₱14,000 a month covers the Intern plan (₱1,760 plus 80%).
      final s = await addSource(start: '2026-12', amount: const Money(1400000));

      final change = await c.read(changeStartDayProvider)(20);

      expect(change.currentKey, '2026-11');
      expect(change.sourcesMoved, 1);
      expect(
        (await c.read(incomeSourceRepositoryProvider).getById(s.id))!
            .startsInPeriod,
        '2026-11',
      );
      final now = await budget('2026-11', 20);
      expect(now.incomeLines.single.source.id, s.id);
      expect(now.totalIncome, const Money(1400000));
      expect(now.isOverAllocated, isFalse);
      expect(now.unallocated, const Money(104000));
      // The untouched 2026-12 entry is gone and made again on Dec 20.
      expect(change.removedEntries.map((e) => e.periodKey), ['2026-12']);
      expect(change.keptEntries, isEmpty);
      expect((await liveRows()).map((r) => r.periodKey), ['2026-11']);
      clock.now = DateTime.utc(2026, 12, 20, 12);
      expect((await budget('2026-12', 20)).totalIncome, const Money(1400000));
    });

    test('entries with workdays or a typed amount are kept', () async {
      await onboard(
        income: const IncomeDraft(
          name: 'Internship',
          payModel: PayModel.perDay,
          amount: Money(70000),
        ),
      );
      final job = await onlySource();
      // The fake clock stands still, so both sources would tie on created_at
      // and the random ids would decide their order. Add the second one a
      // minute later, so "oldest first" is a stored fact.
      clock.advance();
      final allowance = await addSource(start: '2026-12');
      final repo = c.read(periodIncomeRepositoryProvider);
      await repo.setUnits('2026-12', job.id, 20);
      await repo.setAmount('2026-12', allowance.id, const Money(450000));

      final change = await c.read(changeStartDayProvider)(20);

      expect(change.removedEntries, isEmpty);
      expect(
        {for (final e in change.keptEntries) e.incomeSourceId},
        {job.id, allowance.id},
      );
      final rows = await liveRows();
      expect(
        [for (final r in rows) '${r.periodKey} ${r.amountMinor} ${r.units}'],
        unorderedEquals([
          '2026-11 70000 null',
          '2026-11 500000 null',
          '2026-12 70000 20',
          '2026-12 450000 null',
        ]),
      );
      // This month has the per-day source, waiting for its workdays.
      final now = await budget('2026-11', 20);
      expect(now.incomeLines.map((l) => l.source.id), [job.id, allowance.id]);
      expect(now.totalIncome, const Money(500000));
    });

    test('a change that keeps today\'s key changes only the day', () async {
      await onboard(
        income: const IncomeDraft(
          name: 'Internship',
          payModel: PayModel.perDay,
          amount: Money(70000),
        ),
      );
      await addSource(start: '2026-10');
      final before = await snapshot();

      // Day 10: Dec 16 is still in 2026-12.
      final change = await c.read(changeStartDayProvider)(10);

      expect(change.currentKey, '2026-12');
      expect(change.sourcesMoved, 0);
      expect(change.removedEntries, isEmpty);
      final after = await snapshot();
      expect(after.split('\n').skip(1), before.split('\n').skip(1));
      expect(
        (await c.read(settingsRepositoryProvider).get()).periodStartDay,
        10,
      );
    });

    test('a later key (day 20 to day 3) leaves the sources alone', () async {
      await onboard(
        day: 20,
        income: const IncomeDraft(
          name: 'Internship',
          payModel: PayModel.perDay,
          amount: Money(70000),
        ),
      );
      final source = await onlySource();
      expect(source.startsInPeriod, '2026-11');
      final sourcesBefore = await db.select(db.incomeSourcesTable).get();

      final change = await c.read(changeStartDayProvider)(3);

      expect(change.currentKey, '2026-12');
      expect(change.sourcesMoved, 0);
      expect(await db.select(db.incomeSourcesTable).get(), sourcesBefore);
      // 2026-11 keeps its entry; today's period gets one.
      expect((await liveRows()).map((r) => r.periodKey), [
        '2026-11',
        '2026-12',
      ]);
    });

    test('a failure part way changes nothing', () async {
      await onboard();
      final s = await addSource(start: '2026-12');
      final before = await snapshot();
      final failing = ChangeStartDay(
        transactions: c.read(transactionRunnerProvider),
        settings: c.read(settingsRepositoryProvider),
        sources: c.read(incomeSourceRepositoryProvider),
        periodIncome: _FailingPeriodIncome(
          c.read(periodIncomeRepositoryProvider),
        ),
        clock: clock.call,
      );

      await expectLater(failing(20), throwsStateError);

      expect(await snapshot(), before);
      expect(
        (await c.read(incomeSourceRepositoryProvider).getById(s.id))!
            .startsInPeriod,
        '2026-12',
      );
    });
  });

  group('archived sources', () {
    Future<IncomeSource> archivedToday() async {
      await onboard();
      final s = await addSource(start: '2026-11');
      await c.read(incomeActionsProvider).archive(s.id);
      final archived = await c
          .read(incomeSourceRepositoryProvider)
          .getById(s.id);
      expect(archived!.endsInPeriod, '2026-12');
      return archived;
    }

    test(
      'without the fix: earns in a month that starts after its archive',
      () async {
        await archivedToday();
        await c.read(settingsRepositoryProvider).update(periodStartDay: 20);

        // Dec 20 - Jan 19 starts after the Dec 16 archive, yet counts it.
        clock.now = DateTime.utc(2026, 12, 20, 12);
        expect((await budget('2026-12', 20)).totalIncome, const Money(500000));
      },
    );

    test(
      'removing the stale entry is not enough: the last period must move',
      () async {
        final s = await archivedToday();
        await c.read(settingsRepositoryProvider).update(periodStartDay: 20);
        await c
            .read(periodIncomeRepositoryProvider)
            .removeUnusedAfter('2026-11');

        clock.now = DateTime.utc(2026, 12, 20, 12);
        final made = await c
            .read(periodIncomeRepositoryProvider)
            .ensurePeriod('2026-12');
        expect(made.single.incomeSourceId, s.id);
      },
    );

    test(
      'with the fix: the last period moves back and no new entry comes',
      () async {
        final s = await archivedToday();

        final change = await c.read(changeStartDayProvider)(20);

        expect(change.sourcesMoved, 1);
        final after = await c
            .read(incomeSourceRepositoryProvider)
            .getById(s.id);
        expect(after!.startsInPeriod, '2026-11');
        expect(after.endsInPeriod, '2026-11');
        expect(after.archived, isTrue);
        // This month keeps its income; Dec 20 - Jan 19 gets none.
        expect((await budget('2026-11', 20)).totalIncome, const Money(500000));
        clock.now = DateTime.utc(2026, 12, 20, 12);
        expect(
          await c.read(periodIncomeRepositoryProvider).ensurePeriod('2026-12'),
          isEmpty,
        );
        expect((await budget('2026-12', 20)).totalIncome, Money.zero);
      },
    );
  });
}
