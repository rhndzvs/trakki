import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/drift_transaction_runner.dart';
import 'package:trakki/data/repositories/local_allocation_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_period_income_repository.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/data/seed/local_template_applier.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/period_income.dart';
import 'package:trakki/domain/repositories/period_income_repository.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/domain/validators/income_validator.dart';
import 'package:uuid/uuid.dart';

import '../../support/intern_template.dart';
import '../test_harness.dart';

/// Real repository whose ensurePeriod fails after doing its work: the last
/// step before the flag, with real rows already written.
class _FailingPeriodIncome implements PeriodIncomeRepository {
  _FailingPeriodIncome(this._inner);

  final PeriodIncomeRepository _inner;

  @override
  Future<List<PeriodIncome>> ensurePeriod(String periodKey) async {
    await _inner.ensurePeriod(periodKey);
    throw StateError('disk full');
  }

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
  Future<({List<PeriodIncome> removed, List<PeriodIncome> kept})>
  removeUnusedAfter(String periodKey) => _inner.removeUnusedAfter(periodKey);

  @override
  Future<void> remove(String k, String id) => _inner.remove(k, id);
}

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalSettingsRepository settings;
  late LocalCategoryRepository categories;
  late LocalAllocationRepository allocations;
  late LocalIncomeSourceRepository sources;
  late LocalPeriodIncomeRepository periodIncome;

  setUp(() {
    db = openTestDatabase();
    // Midday UTC, so the local calendar day is Nov 20 in any time zone.
    clock = FakeClock(DateTime.utc(2026, 11, 20, 12));
    const uuid = Uuid();
    settings = LocalSettingsRepository(db, clock: clock.call, uuid: uuid);
    categories = LocalCategoryRepository(db, clock: clock.call, uuid: uuid);
    allocations = LocalAllocationRepository(db, clock: clock.call, uuid: uuid);
    sources = LocalIncomeSourceRepository(db, clock: clock.call, uuid: uuid);
    periodIncome = LocalPeriodIncomeRepository(
      db,
      clock: clock.call,
      uuid: uuid,
    );
  });

  tearDown(() => db.close());

  FinishOnboarding build({PeriodIncomeRepository? periods}) => FinishOnboarding(
    transactions: DriftTransactionRunner(db),
    settings: settings,
    templates: LocalTemplateApplier(
      db,
      categories: categories,
      allocations: allocations,
    ),
    incomeSources: sources,
    periodIncome: periods ?? periodIncome,
    clock: clock.call,
  );

  const internWithJob = OnboardingChoices(
    profileName: ' Ana ',
    currencyCode: 'PHP',
    periodStartDay: 3,
    template: internTemplate,
    income: IncomeDraft(
      name: 'Internship',
      payModel: PayModel.perDay,
      amount: Money(70000),
    ),
  );

  const salary = IncomeDraft(
    name: 'Salary',
    payModel: PayModel.fixed,
    amount: Money(500000),
  );

  Future<int> rowCount() async =>
      (await db.select(db.categoriesTable).get()).length +
      (await db.select(db.allocationsTable).get()).length +
      (await db.select(db.incomeSourcesTable).get()).length +
      (await db.select(db.periodIncomeTable).get()).length;

  test(
    'Intern template plus a per-day source sets up the first period',
    () async {
      final didRun = await build().call(internWithJob);

      expect(didRun, isTrue);

      final saved = await settings.get();
      expect(saved.profileName, 'Ana');
      expect(saved.currencyCode, 'PHP');
      expect(saved.periodStartDay, 3);
      expect(saved.onboardingDone, isTrue);

      final cats = await categories.watchActive().first;
      expect(cats.map((c) => c.name), [
        'Commute',
        'Savings',
        'Wants',
        'Family Support',
      ]);
      expect(
        cats.singleWhere((c) => c.name == 'Commute').kind,
        CategoryKind.spending,
      );

      // Nov 20 with start day 3 is the period that starts Nov 3: key 2026-11.
      final allocs = await allocations.watchForPeriod('2026-11').first;
      expect(allocs, hasLength(4));

      final job = (await sources.watchActive().first).single;
      expect(job.name, 'Internship');
      expect(job.payModel, PayModel.perDay);

      final row = (await periodIncome.watchForPeriod('2026-11').first).single;
      expect(row.incomeSourceId, job.id);
      expect(row.amount, const Money(70000));
      expect(row.units, isNull);
    },
  );

  test('before the start day, the first period began last month', () async {
    clock.now = DateTime.utc(2026, 11, 2, 12);

    await build().call(internWithJob);

    expect(await allocations.watchForPeriod('2026-10').first, hasLength(4));
    expect(await allocations.watchForPeriod('2026-11').first, isEmpty);
    expect(await periodIncome.watchForPeriod('2026-10').first, hasLength(1));
  });

  test('fixed income, another currency, and no profile name', () async {
    await build().call(
      const OnboardingChoices(
        currencyCode: 'USD',
        periodStartDay: 1,
        template: StarterTemplates.fiftyThirtyTwenty,
        income: salary,
      ),
    );

    expect((await settings.get()).currencyCode, 'USD');
    expect((await settings.get()).profileName, isNull);
    expect(await categories.watchActive().first, hasLength(3));
    final source = (await sources.watchAll().first).single;
    expect(source.payModel, PayModel.fixed);
    final row = (await periodIncome.watchForPeriod('2026-11').first).single;
    expect(row.incomeSourceId, source.id);
    expect(row.amount, const Money(500000));
    expect((await settings.get()).onboardingDone, isTrue);
  });

  test('without income: everything else is saved', () async {
    final saved = await build().call(
      const OnboardingChoices(
        profileName: 'Ana',
        currencyCode: 'USD',
        periodStartDay: 3,
        template: StarterTemplates.fiftyThirtyTwenty,
      ),
    );

    expect(saved, isTrue);
    expect(await db.select(db.incomeSourcesTable).get(), isEmpty);
    expect(await db.select(db.periodIncomeTable).get(), isEmpty);
    expect(await categories.watchActive().first, hasLength(3));
    expect(await allocations.watchForPeriod('2026-11').first, hasLength(3));
    final after = await settings.get();
    expect(after.profileName, 'Ana');
    expect(after.currencyCode, 'USD');
    expect(after.periodStartDay, 3);
    expect(after.onboardingDone, isTrue);
  });

  test('runs once: a second call does nothing', () async {
    final finish = build();
    await finish.call(internWithJob);
    final before = await rowCount();

    final again = await finish.call(
      const OnboardingChoices(
        currencyCode: 'USD',
        periodStartDay: 15,
        template: StarterTemplates.fiftyThirtyTwenty,
        income: salary,
      ),
    );

    expect(again, isFalse);
    expect(await rowCount(), before);
    final saved = await settings.get();
    expect(saved.currencyCode, 'PHP');
    expect(saved.periodStartDay, 3);
  });

  for (final (label, name, error) in [
    ('an empty name', '  ', IncomeValidationError.nameEmpty),
    ('a 31-character name', 'x' * 31, IncomeValidationError.nameTooLong),
  ]) {
    test('$label fails midway and saves nothing, and a retry works', () async {
      // The template is applied, then the name fails validation.
      final badIncome = OnboardingChoices(
        currencyCode: 'USD',
        periodStartDay: 3,
        template: internTemplate,
        income: IncomeDraft(
          name: name,
          payModel: PayModel.perDay,
          amount: const Money(70000),
        ),
      );

      await expectLater(
        build().call(badIncome),
        throwsA(
          isA<IncomeValidationException>().having(
            (e) => e.error,
            'error',
            error,
          ),
        ),
      );

      final saved = await settings.get();
      expect(saved.onboardingDone, isFalse);
      expect(saved.currencyCode, 'PHP');
      expect(saved.periodStartDay, 1);
      expect(await rowCount(), 0);

      expect(await build().call(internWithJob), isTrue);
      expect(await categories.watchActive().first, hasLength(4));
    });
  }

  test('a failure at the last step before the flag saves nothing', () async {
    final failing = _FailingPeriodIncome(periodIncome);

    await expectLater(
      build(periods: failing).call(internWithJob),
      throwsStateError,
    );

    expect((await settings.get()).onboardingDone, isFalse);
    expect((await settings.get()).profileName, isNull);
    expect((await settings.get()).periodStartDay, 1);
    expect(await rowCount(), 0);
  });
}
