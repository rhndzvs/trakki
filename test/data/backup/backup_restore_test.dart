import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/utils/date_only.dart';
import 'package:trakki/data/backup/backup_restorer.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/backup/backup_file_service.dart';
import 'package:trakki/domain/backup/backup_parser.dart';
import 'package:trakki/domain/calculators/dashboard_aggregator.dart';
import 'package:trakki/domain/calculators/dashboard_range.dart';
import 'package:trakki/domain/calculators/period_summary_batch.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/category_actions.dart';
import 'package:trakki/domain/usecases/export_transactions_csv.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/backup/presentation/backup_messages.dart';

import '../../support/fake_backup_file_service.dart';
import '../test_harness.dart';

// Nov 20, 2026, midday UTC: with start day 3, today's period is 2026-11.
const List<String> _keys = ['2026-09', '2026-10', '2026-11'];

/// A database with the app's real providers, a fixed clock, and a fake
/// file service.
class _Env {
  _Env() : db = openTestDatabase() {
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock.call),
        backupFileServiceProvider.overrideWithValue(files),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
  }

  final AppDatabase db;
  final FakeClock clock = FakeClock(DateTime.utc(2026, 11, 20, 12));
  final FakeBackupFileService files = FakeBackupFileService();
  late final ProviderContainer c;

  T read<T>(ProviderListenable<T> provider) => c.read(provider);

  Future<BackupDocument> export() => read(backupReaderProvider).readAll();

  /// Every row of every table, soft-deleted ones too, as plain maps.
  Future<Map<String, List<Map<String, Object?>>>> rawRows() async {
    final result = <String, List<Map<String, Object?>>>{};
    for (final table in BackupTables.all) {
      final rows = await db
          .customSelect('SELECT * FROM $table ORDER BY id')
          .get();
      result[table] = [for (final r in rows) r.data];
    }
    return result;
  }

  Future<Category> category(String name) async => (await read(
    categoryRepositoryProvider,
  ).watchAll().first).singleWhere((c) => c.name == name);

  Future<Transaction> spend(
    String categoryName,
    int amount,
    DateTime day, {
    String? note,
  }) async => read(transactionActionsProvider).add(
    TransactionDraft(
      type: TransactionType.expense,
      amount: Money(amount),
      occurredOn: day,
      categoryId: (await category(categoryName)).id,
      note: note,
    ),
  );

  /// The Intern template with everything a backup must carry: a per-day
  /// source with workdays, a custom commute rate, an archived source, an
  /// archived category with history, a one-off income, a period whose
  /// leftover is not added to savings, and a deleted transaction.
  Future<void> seedEverything() async {
    await read(finishOnboardingProvider)(
      const OnboardingChoices(
        currencyCode: 'PHP',
        periodStartDay: 3,
        template: StarterTemplates.intern,
        income: IncomeDraft(
          name: 'Internship',
          payModel: PayModel.perDay,
          amount: Money(70000),
        ),
      ),
    );
    final gig = await read(incomeActionsProvider).add(
      const IncomeSourceDraft(
        name: 'Tutoring',
        payModel: PayModel.fixed,
        amount: Money(300000),
        startsInPeriod: '2026-09',
      ),
    );
    for (final key in _keys) {
      await read(preparePeriodProvider)(key);
    }
    await read(incomeActionsProvider).archive(gig.id);

    final internship = (await read(
      incomeSourceRepositoryProvider,
    ).watchAll().first).singleWhere((s) => s.name == 'Internship');
    await read(periodIncomeRepositoryProvider)
        .setUnits('2026-11', internship.id, 20);

    final commute = await category('Commute');
    await read(saveAllocationProvider)(
      periodKey: '2026-11',
      categoryId: commute.id,
      mode: AllocationMode.fixed,
      value: 176000,
      setUnits: true,
      units: 8,
      unitRate: const Money(25000),
    );
    await read(periodBudgetRepositoryProvider)
        .setAddUnallocatedToSavings('2026-10', false);

    await spend(
      'Wants',
      25000,
      DateTime.utc(2026, 11, 5),
      note: 'Lunch, "big"',
    );
    await spend('Savings', 400000, DateTime.utc(2026, 11, 6));
    await spend('Wants', 30000, DateTime.utc(2026, 10, 10));
    await spend('Family Support', 50000, DateTime.utc(2026, 9, 15));
    await read(transactionActionsProvider).add(
      TransactionDraft(
        type: TransactionType.income,
        amount: const Money(150000),
        occurredOn: DateTime.utc(2026, 11, 7),
        note: 'Gift',
      ),
    );

    final snacks = await read(categoryActionsProvider).add(
      const CategoryDraft(
        name: 'Snacks',
        kind: CategoryKind.spending,
        iconKey: 'coffee',
        colorKey: 'gold',
      ),
    );
    await spend('Snacks', 12000, DateTime.utc(2026, 11, 8));
    await read(categoryActionsProvider).archive(snacks.id);

    final mistake = await spend('Wants', 99900, DateTime.utc(2026, 11, 9));
    await read(transactionActionsProvider).delete(mistake.id);
  }

  /// Every number Budget and Overview show, for every period, as text.
  Future<String> screenNumbers() async {
    final from = DateTime.utc(2026, 1, 1);
    final to = DateTime.utc(2026, 12, 31);
    final results = PeriodSummaryBatch.build(
      periods: [for (final k in _keys) BudgetPeriod.fromKey(k, 3)],
      today: DateOnly.today(clock.call),
      categories: await read(categoryRepositoryProvider).watchAll().first,
      sources: await read(incomeSourceRepositoryProvider).watchAll().first,
      allocations: await read(allocationRepositoryProvider)
          .watchInKeyRange('2026-01', '2026-12')
          .first,
      periodIncomes: await read(periodIncomeRepositoryProvider)
          .watchInKeyRange('2026-01', '2026-12')
          .first,
      periodBudgets: await read(periodBudgetRepositoryProvider)
          .watchInKeyRange('2026-01', '2026-12')
          .first,
      transactions: await read(transactionRepositoryProvider)
          .watchInRange(from, to)
          .first,
    );
    final out = StringBuffer();
    for (final r in results) {
      final s = r.summary;
      out.writeln(
        '${r.period.key} income ${s.totalIncome} oneOff ${s.oneOffIncome} '
        'allocated ${s.totalAllocated} left ${s.unallocated} '
        'over ${s.overAllocatedBy} tx ${r.transactionCount}',
      );
      for (final i in s.incomeLines) {
        out.writeln('  source ${i.source.name} ${i.income}');
      }
      for (final l in s.lines) {
        out.writeln(
          '  ${l.category.name} ${l.allocated} target ${l.target} '
          'actual ${l.actual} remaining ${l.remaining} ${l.status}',
        );
      }
    }
    for (final range in const [AllTimeRange(), ThisPeriodRange()]) {
      final d = DashboardAggregator.summarize(
        results: results,
        range: range,
        currentKey: '2026-11',
      );
      out.writeln(
        'overview $range income ${d.totalIncome} spent ${d.totalSpent} '
        'saved ${d.totalSaved} periods ${d.periods.length}',
      );
      for (final t in d.categoryTotals) {
        out.writeln('  ${t.category.name} ${t.actual} / ${t.budget}');
      }
    }
    return out.toString();
  }
}

/// The tables of [d] as JSON, without the export time.
Object? _tables(BackupDocument d) => d.toJson()['tables'];

String _fileText(BackupDocument d) => jsonEncode(d.toJson());

void main() {
  test(
    'round trip: everything comes back exactly, and so do the numbers',
    () async {
      final source = _Env();
      await source.seedEverything();
      final before = await source.export();
      final numbersBefore = await source.screenNumbers();

      // Sanity: the seed really has what this test is about.
      expect(before.incomeSources.where((s) => s.archived), hasLength(1));
      expect(before.categories.where((c) => c.archived), hasLength(1));
      expect(before.transactions.where((t) => t.type == 'income'), isNotEmpty);
      expect(
        before.allocations.where(
          (a) => a.unitRateMinor == 25000 && a.units == 8,
        ),
        hasLength(1),
      );
      expect(before.periodIncome.where((p) => p.units == 20), hasLength(1));

      final target = _Env();
      final picked = target
          .read(restoreBackupProvider)
          .check(_fileText(before));
      expect(picked, isA<RestorePicked>());
      final done = await target
          .read(restoreBackupProvider)
          .restore((picked as RestorePicked).document);
      expect(done.periodPrepared, isTrue);

      final after = await target.export();
      expect(_tables(after), _tables(before));
      expect(await target.screenNumbers(), numbersBefore);
      // The empty database ends with no extra rows at all.
      final raw = await target.rawRows();
      for (final table in BackupTables.all) {
        expect(
          raw[table]!.map((r) => r['id']).toSet(),
          ((_tables(before)! as JsonMap)[table]! as List)
              .map((r) => (r as JsonMap)['id'])
              .toSet(),
          reason: table,
        );
      }
    },
  );

  test(
    'a deleted transaction is not exported and does not come back',
    () async {
      final env = _Env();
      await env.seedEverything();
      final deleted = (await env.rawRows())['transactions']!
          .where((r) => r['deleted_at'] != null)
          .single['id'];
      final doc = await env.export();
      expect(doc.transactions.map((t) => t.id), isNot(contains(deleted)));
      expect(_fileText(doc), isNot(contains('$deleted')));
      expect(_fileText(doc), isNot(contains('deleted_at')));
      // No calculated totals in the file either.
      expect(_fileText(doc), isNot(contains('total')));

      await env.read(backupWriterProvider).replaceAll(doc);
      final ids = (await env.rawRows())['transactions']!.map((r) => r['id']);
      expect(ids, isNot(contains(deleted)));
    },
  );

  test('restore replaces: none of the old rows survive', () async {
    final source = _Env();
    await source.seedEverything();
    final backup = await source.export();

    final target = _Env();
    await target.read(finishOnboardingProvider)(
      const OnboardingChoices(
        currencyCode: 'USD',
        periodStartDay: 1,
        template: StarterTemplates.fiftyThirtyTwenty,
      ),
    );
    final old = await target.spend('Wants', 5000, DateTime.utc(2026, 11, 2));
    final gone = await target.spend('Needs', 7000, DateTime.utc(2026, 11, 3));
    await target.read(transactionActionsProvider).delete(gone.id);
    final oldRaw = await target.rawRows();

    await target.read(restoreBackupProvider).restore(backup);

    final raw = await target.rawRows();
    for (final table in BackupTables.all) {
      final oldIds = oldRaw[table]!.map((r) => r['id']).toSet();
      final newIds = raw[table]!.map((r) => r['id']).toSet();
      expect(newIds.intersection(oldIds), isEmpty, reason: table);
    }
    expect(raw['transactions']!.map((r) => r['id']), isNot(contains(old.id)));
    expect(raw['transactions']!.every((r) => r['deleted_at'] == null), isTrue);
    final settings = await target.read(settingsRepositoryProvider).get();
    expect(settings.currencyCode, 'PHP');
    expect(settings.periodStartDay, 3);
  });

  test('a restore saves onboarding as done', () async {
    final env = _Env();
    // The app makes the settings row on its first read, as here.
    await env.read(settingsRepositoryProvider).get();
    final file = await env.export();
    expect(file.settings.onboardingDone, isFalse);
    await env.read(backupWriterProvider).replaceAll(file);
    expect(
      (await env.read(settingsRepositoryProvider).get()).onboardingDone,
      isTrue,
    );
  });

  test(
    'all or nothing: a failure halfway leaves the old data intact',
    () async {
      final source = _Env();
      await source.seedEverything();
      final backup = await source.export();

      final target = _Env();
      await target.read(finishOnboardingProvider)(
        const OnboardingChoices(
          currencyCode: 'USD',
          periodStartDay: 1,
          template: StarterTemplates.fiftyThirtyTwenty,
        ),
      );
      await target.spend('Wants', 5000, DateTime.utc(2026, 11, 2));
      final before = await target.rawRows();

      var inserted = 0;
      final failing = BackupRestorer(
        target.db,
        beforeInsert: (table, index) {
          // Settings, sources, income, categories, and budgets are in by
          // now; fail on the third transaction.
          if (table == BackupTables.transactions && index == 2) {
            throw StateError('disk full');
          }
          inserted++;
        },
      );
      await expectLater(failing.replaceAll(backup), throwsStateError);
      expect(inserted, greaterThan(10));
      expect(await target.rawRows(), before);
    },
  );

  group('refused files change nothing and say why', () {
    late _Env env;
    late Map<String, List<Map<String, Object?>>> before;
    late JsonMap good;

    setUp(() async {
      env = _Env();
      await env.seedEverything();
      before = await env.rawRows();
      good = (await env.export()).toJson();
    });

    Future<void> expectRefused(
      String? text,
      BackupProblem problem, {
      Object? pickError,
    }) async {
      env.files
        ..nextPick = text
        ..pickError = pickError;
      final result = await env.read(restoreBackupProvider).pick();
      expect(
        result,
        isA<RestoreRefused>().having((r) => r.problem, 'problem', problem),
      );
      final message = BackupMessages.forProblem(problem);
      expect(message, endsWith('.'));
      expect(message, isNot(contains('JSON')));
      expect(await env.rawRows(), before);
    }

    JsonMap copy() => jsonDecode(jsonEncode(good)) as JsonMap;
    List<JsonMap> rows(JsonMap f, String t) =>
        ((f['tables']! as JsonMap)[t]! as List).cast<JsonMap>();

    test('not JSON', () => expectRefused('just a note', BackupProblem.notJson));

    test('wrong marker', () {
      final f = copy()..['format'] = 'budget-app';
      return expectRefused(jsonEncode(f), BackupProblem.notTrakkiBackup);
    });

    test('newer schema version', () {
      final f = copy()
        ..['schemaVersion'] = AppDatabase.currentSchemaVersion + 1;
      return expectRefused(jsonEncode(f), BackupProblem.newerVersion);
    });

    test('missing table', () {
      final f = copy();
      (f['tables']! as JsonMap).remove('allocations');
      return expectRefused(jsonEncode(f), BackupProblem.missingTable);
    });

    test('duplicate ids', () {
      final f = copy();
      final tx = rows(f, 'transactions');
      tx[1]['id'] = tx[0]['id'];
      return expectRefused(jsonEncode(f), BackupProblem.duplicateId);
    });

    test('a transaction pointing to a missing category', () {
      final f = copy();
      rows(f, 'transactions').firstWhere(
        (t) => t['type'] == 'expense',
      )['category_id'] = 'no-such-category';
      return expectRefused(jsonEncode(f), BackupProblem.missingReference);
    });

    test('negative amount', () {
      final f = copy();
      rows(f, 'transactions').first['amount_minor'] = -500;
      return expectRefused(jsonEncode(f), BackupProblem.badValue);
    });

    test('over the size limit, as text', () {
      final f = copy()..['padding'] = 'x' * BackupFormat.maxBytes;
      return expectRefused(jsonEncode(f), BackupProblem.tooLarge);
    });

    test(
      'over the size limit, refused before reading',
      () => expectRefused(
        null,
        BackupProblem.tooLarge,
        pickError: const BackupFileTooLargeException(30 * 1024 * 1024),
      ),
    );

    test(
      'not text at all',
      () => expectRefused(
        null,
        BackupProblem.notTrakkiBackup,
        pickError: const FormatException('Bad UTF-8'),
      ),
    );

    test('a cancelled picker is not an error', () async {
      env.files.nextPick = null;
      expect(
        await env.read(restoreBackupProvider).pick(),
        isA<RestoreCancelled>(),
      );
      expect(await env.rawRows(), before);
    });
  });

  test('a failure setting up today\'s period keeps the restore', () async {
    final source = _Env();
    await source.seedEverything();
    final backup = await source.export();

    final target = _Env();
    final restore = RestoreBackup(
      files: target.files,
      writer: target.read(backupWriterProvider),
      prepareCurrentPeriod: (_) => Future.error(StateError('no space')),
      clock: target.clock.call,
      currentSchemaVersion: AppDatabase.currentSchemaVersion,
    );
    final done = await restore.restore(backup);
    expect(done.periodPrepared, isFalse);
    expect(_tables(await target.export()), _tables(backup));
  });

  test('sharing: names, bytes, and mime types', () async {
    final env = _Env();
    await env.seedEverything();

    expect(await env.read(createBackupProvider)(), ShareOutcome.shared);
    final backup = env.files.shared.single;
    expect(backup.fileName, 'trakki-backup-2026-11-20.json');
    expect(backup.mimeType, 'application/json');
    final parsed = BackupParser.parse(
      backup.text,
      currentSchemaVersion: AppDatabase.currentSchemaVersion,
    );
    expect(parsed, isA<BackupValid>());
    expect(
      (parsed as BackupValid).document.exportedAt,
      DateTime.utc(2026, 11, 20, 12),
    );
    expect(parsed.document.appVersion, '1.0.0+1');

    expect(
      await env.read(exportTransactionsCsvProvider)(),
      CsvExportResult.shared,
    );
    final csv = env.files.shared.last;
    expect(csv.fileName, 'trakki-transactions-2026-11-20.csv');
    expect(csv.mimeType, 'text/csv');
    expect(csv.bytes.take(3), [0xEF, 0xBB, 0xBF], reason: 'UTF-8 BOM');
    final lines = csv.text.split('\r\n');
    // utf8.decode drops the BOM the bytes above start with.
    expect(lines.first, 'Date,Type,Category,Amount,Note');
    // Oldest first; the deleted one is not there; the archived category
    // keeps its name.
    expect(lines[1], '2026-09-15,expense,Family Support,500.00,');
    expect(lines.where((l) => l.contains('Snacks')), hasLength(1));
    expect(lines.where((l) => l.contains('999.00')), isEmpty);
    expect(csv.text, contains(',"Lunch, ""big"""'));

    env.files.shareOutcome = ShareOutcome.dismissed;
    expect(await env.read(createBackupProvider)(), ShareOutcome.dismissed);
  });

  test('CSV with no transactions shares nothing', () async {
    final env = _Env();
    await env.read(settingsRepositoryProvider).get();
    expect(
      await env.read(exportTransactionsCsvProvider)(),
      CsvExportResult.empty,
    );
    expect(env.files.shared, isEmpty);
  });

  test('5,000 transactions back up and restore within a few seconds', () async {
    final source = _Env();
    await source.seedEverything();
    final wants = await source.category('Wants');
    final now = DateTime.utc(2026, 11, 20, 12);
    await source.db.batch((b) {
      b.insertAll(source.db.transactionsTable, [
        for (var i = 0; i < 5000; i++)
          TransactionsTableCompanion.insert(
            id: 'bulk-$i',
            createdAt: now,
            updatedAt: now,
            type: 'expense',
            amountMinor: 100 + i,
            categoryId: Value(wants.id),
            occurredOn: '2026-11-${(3 + i % 18).toString().padLeft(2, '0')}',
            note: Value('Item $i'),
          ),
      ]);
    });

    final target = _Env();
    final watch = Stopwatch()..start();
    final backup = await source.export();
    final picked =
        target.read(restoreBackupProvider).check(_fileText(backup))
            as RestorePicked;
    await target.read(restoreBackupProvider).restore(picked.document);
    final after = await target.export();
    watch.stop();

    expect(after.transactions, hasLength(backup.transactions.length));
    expect(backup.transactions.length, greaterThan(5000));
    expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
  });
}
