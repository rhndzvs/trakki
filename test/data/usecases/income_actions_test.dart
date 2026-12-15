import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/drift_transaction_runner.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_period_income_repository.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/domain/calculators/income_calculator.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/validators/income_validator.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalIncomeSourceRepository sources;
  late LocalPeriodIncomeRepository periodIncome;
  late IncomeActions actions;

  // The fake clock is Nov 3, 2026; the start day defaults to 1, so today's
  // period is 2026-11.
  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    sources = LocalIncomeSourceRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    periodIncome = LocalPeriodIncomeRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    actions = IncomeActions(
      transactions: DriftTransactionRunner(db),
      sources: sources,
      periodIncome: periodIncome,
      settings: LocalSettingsRepository(
        db,
        clock: clock.call,
        uuid: const Uuid(),
      ),
      clock: clock.call,
    );
  });

  tearDown(() => db.close());

  IncomeSourceDraft draft({
    String name = 'Allowance',
    PayModel payModel = PayModel.fixed,
    Money? amount = const Money(500000),
    String start = '2026-11',
  }) => IncomeSourceDraft(
    name: name,
    payModel: payModel,
    amount: amount,
    startsInPeriod: start,
  );

  Future<List<String>> keysFor(String sourceId) async => [
    for (final r in await (db.select(
      db.periodIncomeTable,
    )..where((t) => t.incomeSourceId.equals(sourceId))).get())
      r.periodKey,
  ]..sort();

  Future<Money> incomeIn(String key) async => IncomeCalculator.totalIncome(
    period: BudgetPeriod.fromKey(key, 1),
    sources: await sources.watchAll().first,
    periodIncomes: await periodIncome.watchForPeriod(key).first,
    transactions: const [],
  );

  Matcher refused(IncomeValidationError error) => throwsA(
    isA<IncomeValidationException>().having((e) => e.error, 'error', error),
  );

  group('add', () {
    test('starting today: a row for today only, none in the past', () async {
      final s = await actions.add(draft(name: '  Allowance '));
      expect(s.name, 'Allowance');
      expect(s.startsInPeriod, '2026-11');
      expect(await keysFor(s.id), ['2026-11']);
      expect(await incomeIn('2026-11'), const Money(500000));

      // The phantom case: opening October gives it no row and no income.
      await periodIncome.ensurePeriod('2026-10');
      expect(await keysFor(s.id), ['2026-11']);
      expect(await incomeIn('2026-10'), Money.zero);
    });

    test('an earlier fixed start counts in every month since', () async {
      final s = await actions.add(draft(start: '2026-09'));
      expect(await keysFor(s.id), ['2026-09', '2026-10', '2026-11']);
      for (final key in ['2026-09', '2026-10', '2026-11']) {
        expect(await incomeIn(key), const Money(500000), reason: key);
      }
      expect(await incomeIn('2026-08'), Money.zero);
    });

    test('an earlier per-day start adds nothing until workdays', () async {
      final s = await actions.add(
        draft(
          name: 'Internship',
          payModel: PayModel.perDay,
          amount: const Money(70000),
          start: '2026-10',
        ),
      );
      expect(await keysFor(s.id), ['2026-10', '2026-11']);
      final rows = await db.select(db.periodIncomeTable).get();
      expect(rows.every((r) => r.units == null), isTrue);
      expect(rows.every((r) => r.amountMinor == 70000), isTrue);
      expect(await incomeIn('2026-10'), Money.zero);

      await periodIncome.setUnits('2026-10', s.id, 10);
      expect(await incomeIn('2026-10'), const Money(700000));
    });

    test('every rule is checked and nothing is written', () async {
      for (final (bad, error) in [
        (draft(name: ' '), IncomeValidationError.nameEmpty),
        (draft(name: 'a' * 31), IncomeValidationError.nameTooLong),
        (draft(amount: Money.zero), IncomeValidationError.amountNotPositive),
        (draft(amount: null), IncomeValidationError.amountNotPositive),
        (draft(start: '2026-12'), IncomeValidationError.startInFuture),
        (draft(start: '2024-10'), IncomeValidationError.startTooFarBack),
      ]) {
        await expectLater(actions.add(bad), refused(error));
      }
      expect(await db.select(db.incomeSourcesTable).get(), isEmpty);
      expect(await db.select(db.periodIncomeTable).get(), isEmpty);
    });

    test('24 periods back is the limit and creates 25 rows', () async {
      final s = await actions.add(draft(start: '2024-11'));
      expect(await keysFor(s.id), hasLength(25));
    });
  });

  test('rename trims and checks the name', () async {
    final s = await actions.add(draft());
    await actions.rename(s.id, '  Salary ');
    expect((await sources.getById(s.id))!.name, 'Salary');
    await expectLater(
      actions.rename(s.id, 'a' * 31),
      refused(IncomeValidationError.nameTooLong),
    );
    expect((await sources.getById(s.id))!.name, 'Salary');
  });

  group('archive and restore', () {
    test('archive ends it today; past income stays, later gets none', () async {
      final s = await actions.add(draft(start: '2026-10'));
      final before = await db.select(db.periodIncomeTable).get();

      await actions.archive(s.id);

      final archived = (await sources.getById(s.id))!;
      expect(archived.archived, isTrue);
      expect(archived.endsInPeriod, '2026-11');
      expect(await db.select(db.periodIncomeTable).get(), before);
      expect(await incomeIn('2026-10'), const Money(500000));
      expect(await incomeIn('2026-11'), const Money(500000));

      await periodIncome.ensurePeriod('2026-12');
      expect(await keysFor(s.id), ['2026-10', '2026-11']);
    });

    test('restore starts it today; months in between stay empty', () async {
      final s = await actions.add(draft(start: '2026-10'));
      await actions.archive(s.id);

      // Three months later.
      clock.now = DateTime.utc(2027, 2, 3, 9);
      await periodIncome.ensurePeriod('2026-12');
      await periodIncome.ensurePeriod('2027-01');
      await actions.restore(s.id);

      final restored = (await sources.getById(s.id))!;
      expect(restored.archived, isFalse);
      expect(restored.startsInPeriod, '2027-02');
      expect(restored.endsInPeriod, isNull);
      expect(await keysFor(s.id), ['2026-10', '2026-11', '2027-02']);
      // The gap stays empty even when those months are opened again.
      await periodIncome.ensurePeriod('2026-12');
      await periodIncome.ensurePeriod('2027-01');
      expect(await keysFor(s.id), ['2026-10', '2026-11', '2027-02']);
      expect(await incomeIn('2026-12'), Money.zero);
      // Old months keep counting.
      expect(await incomeIn('2026-10'), const Money(500000));
      // The new row copies the latest earlier amount.
      expect(await incomeIn('2027-02'), const Money(500000));
    });
  });
}
