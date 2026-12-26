import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/currencies.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/backup/backup_restorer.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/backup/backup_file_service.dart';
import 'package:trakki/domain/backup/backup_parser.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/app_theme_mode.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/models/transfer.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/category_actions.dart';
import 'package:trakki/domain/usecases/export_transactions_csv.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/backup/presentation/backup_messages.dart';

import '../../support/fake_backup_file_service.dart';
import '../../support/intern_template.dart';
import '../../support/screen_numbers.dart';
import '../test_harness.dart';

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

  /// Midday UTC: with start day 3, today's period is 2026-11.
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
    String? accountId,
  }) async => read(transactionActionsProvider).add(
    TransactionDraft(
      type: TransactionType.expense,
      amount: Money(amount),
      occurredOn: day,
      categoryId: (await category(categoryName)).id,
      note: note,
      accountId: accountId,
    ),
  );

  Future<Account> addAccount(String name, int amount) => read(
    accountActionsProvider,
  ).add(name: name, iconKey: AccountIconKeys.wallet, amount: Money(amount));

  /// The Intern template with everything a backup must carry: a per-day
  /// source with workdays, a custom commute rate, an archived source, an
  /// archived category with history, a one-off income, a period whose
  /// leftover is not added to savings, a corrected account, an archived
  /// account with a transfer into it, a deleted transfer, and a deleted
  /// transaction.
  Future<void> seedEverything() async {
    await read(finishOnboardingProvider)(
      const OnboardingChoices(
        currencyCode: 'PHP',
        periodStartDay: 3,
        template: internTemplate,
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
    for (final key in seededKeys) {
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

    final gcash = await addAccount('GCash', 500000);
    await read(accountActionsProvider).edit(
      gcash.id,
      name: 'GCash',
      iconKey: AccountIconKeys.deviceMobile,
      newAmount: const Money(480000),
    );
    final closed = await addAccount('Old bank', 100);
    Future<Transfer> move(int amount) => read(transferActionsProvider).add(
      TransferDraft(
        fromId: gcash.id,
        toId: closed.id,
        amount: Money(amount),
        occurredOn: DateTime.utc(2026, 11, 4),
      ),
    );
    await move(1500);
    final undone = await move(77700);
    await read(transferActionsProvider).delete(undone.id);
    await read(accountActionsProvider).archive(closed.id);
    await spend(
      'Wants',
      25000,
      DateTime.utc(2026, 11, 5),
      note: 'Lunch, "big"',
      accountId: gcash.id,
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
  Future<String> numbers() => screenNumbers(c, clock.call);
}

/// The income of the phone that a restore replaces.
const _allowance = IncomeDraft(
  name: 'Allowance',
  payModel: PayModel.fixed,
  amount: Money(500000),
);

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
      final numbersBefore = await source.numbers();

      // Sanity: the seed really has what this test is about.
      expect(before.incomeSources.where((s) => s.archived), hasLength(1));
      expect(before.categories.where((c) => c.archived), hasLength(1));
      expect(before.accounts.where((a) => a.archived), hasLength(1));
      expect(before.accountCorrections.single.amountMinor, -20000);
      // The deleted one is not in the file.
      expect(before.transfers.single.amountMinor, 1500);
      expect(before.transactions.where((t) => t.accountId != null), isNotEmpty);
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
      expect(await target.numbers(), numbersBefore);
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
        income: _allowance,
      ),
    );
    final old = await target.spend('Wants', 5000, DateTime.utc(2026, 11, 2));
    // In an account, so the old rows also depend on each other.
    final cash = await target.addAccount('Cash', 9000);
    final gone = await target.spend(
      'Needs',
      7000,
      DateTime.utc(2026, 11, 3),
      accountId: cash.id,
    );
    await target
        .read(transferActionsProvider)
        .add(
          TransferDraft(
            fromId: cash.id,
            toId: (await target.addAccount('Bank', 0)).id,
            amount: const Money(100),
            occurredOn: DateTime.utc(2026, 11, 3),
          ),
        );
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

  test('every currency saves, backs up, and restores', () async {
    final source = _Env();
    final target = _Env();
    for (final currency in Currencies.all) {
      await source
          .read(settingsRepositoryProvider)
          .update(currencyCode: currency.code);
      final picked = target
          .read(restoreBackupProvider)
          .check(_fileText(await source.export()));
      await target
          .read(restoreBackupProvider)
          .restore((picked as RestorePicked).document);
      final restored = await target.read(settingsRepositoryProvider).get();
      expect(restored.currencyCode, currency.code);
    }
  });

  test('every appearance choice survives a backup and restore', () async {
    final source = _Env();
    await source.seedEverything();
    final target = _Env();
    for (final mode in AppThemeMode.values) {
      await source.read(settingsRepositoryProvider).update(themeMode: mode);
      final picked = target
          .read(restoreBackupProvider)
          .check(_fileText(await source.export()));
      await target
          .read(restoreBackupProvider)
          .restore((picked as RestorePicked).document);
      final restored = await target.read(settingsRepositoryProvider).get();
      expect(restored.themeMode, mode);
    }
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

  test('a 30-character name from before the 15 limit still restores, and '
      'backs up again', () async {
    final env = _Env();
    await env.seedEverything();
    final json = (await env.export()).toJson();
    final old = 'x' * 30;
    (((json['tables']! as JsonMap)[BackupTables.settings]! as List).single
            as JsonMap)['profile_name'] =
        old;
    env.files.nextPick = jsonEncode(json);

    final picked = await env.read(restoreBackupProvider).pick();
    await env
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    expect((await env.read(settingsRepositoryProvider).get()).profileName, old);
    expect((await env.export()).settings.profileName, old);
  });

  test('a long income name from an older setup is shortened, and nothing '
      'else changes', () async {
    final source = _Env();
    await source.seedEverything();
    final numbers = await source.numbers();
    final internship = (await source.export()).incomeSources.singleWhere(
      (s) => s.name == 'Internship',
    );
    // The repository has no length limit, as setup once had none.
    await source
        .read(incomeSourceRepositoryProvider)
        .rename(internship.id, 'x' * 45);
    final file = await source.export();

    final target = _Env();
    target.files.nextPick = _fileText(file);
    final picked = await target.read(restoreBackupProvider).pick();
    expect(picked, isA<RestorePicked>());
    await target
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    final expected = file.toJson();
    ((expected['tables']! as JsonMap)[BackupTables.incomeSources]! as List)
            .cast<JsonMap>()
            .singleWhere((s) => s['id'] == internship.id)['name'] =
        'x' * 30;
    expect(_tables(await target.export()), expected['tables']);
    expect(
      (await target.numbers()).replaceAll('x' * 30, 'Internship'),
      numbers,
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
          income: _allowance,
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
    expect(lines.first, 'Date,Type,Category,Amount,Note,Account,To account');
    // Oldest first; the deleted one is not there; the archived category
    // keeps its name.
    expect(lines[1], '2026-09-15,expense,Family Support,500.00,,,');
    expect(lines.where((l) => l.contains('Snacks')), hasLength(1));
    expect(lines.where((l) => l.contains('999.00')), isEmpty);
    expect(csv.text, contains(',"Lunch, ""big""",GCash,\r\n'));
    // The archived account keeps its name, and the deleted transfer is out.
    expect(lines.where((l) => l.contains('transfer')), [
      '2026-11-04,transfer,,15.00,,GCash,Old bank',
    ]);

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

  test('CSV with only a transfer is still shared', () async {
    final env = _Env();
    await env.read(settingsRepositoryProvider).get();
    final from = await env.addAccount('Cash', 100);
    final to = await env.addAccount('Bank', 0);
    await env
        .read(transferActionsProvider)
        .add(
          TransferDraft(
            fromId: from.id,
            toId: to.id,
            amount: const Money(100),
            occurredOn: DateTime.utc(2026, 11, 3),
          ),
        );
    expect(
      await env.read(exportTransactionsCsvProvider)(),
      CsvExportResult.shared,
    );
    expect(
      env.files.shared.single.text,
      endsWith('2026-11-03,transfer,,1.00,,Cash,Bank\r\n'),
    );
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
