import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/backup/backup_file_service.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/backup/presentation/backup_messages.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';

import '../../domain/backup/backup_fixtures.dart';
import '../../support/app_test_cleanup.dart';
import '../../support/fake_backup_file_service.dart';
import '../../support/open_settings.dart';
import '../budget/budget_test_harness.dart';

/// A backup from another phone: start day 3, ₱700 × 20 workdays plus a
/// ₱1,000 one-off (₱15,000 in 2026-11), a "Groceries" category, and a
/// "Lunch" expense on Nov 5, 2026.
String _otherPhoneBackup() {
  final file = fullFile();
  rowsIn(file, 'categories').single['name'] = 'Groceries';
  return encode(file);
}

void main() {
  late BudgetHarness h;
  late FakeBackupFileService files;

  setUp(() {
    h = BudgetHarness();
    files = FakeBackupFileService();
  });

  // Today is Nov 20, 2026; with start day 3 the period is Nov 3 - Dec 2.

  Future<void> launch(WidgetTester tester) async {
    h.useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
          backupFileServiceProvider.overrideWithValue(files),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  /// A tab, or Settings, which is behind Home's profile circle.
  Future<void> goTo(WidgetTester tester, String tab) async {
    if (tab == 'Settings') return openSettings(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  Finder button(String label) => find.widgetWithText(AppButton, label).last;

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label));
    await tester.tap(button(label));
    await h.settle(tester);
  }

  Future<void> addExpense(WidgetTester tester, {String note = 'Coffee'}) async {
    final id = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              type: TransactionType.expense,
              amount: const Money(15000),
              occurredOn: DateTime.utc(2026, 11, 10),
              categoryId: id,
              note: note,
            ),
          ),
    );
    await h.settle(tester);
  }

  group('Settings, Data', () {
    testWidgets('shows three rows and the privacy note; cleanup ran once', (
      tester,
    ) async {
      await h.onboard(tester);
      await launch(tester);
      expect(files.leftoverCleanups, 1);
      await goTo(tester, 'Settings');

      expect(find.text('Data'), findsOneWidget);
      expect(find.text('Back up data'), findsOneWidget);
      expect(find.text('Restore from backup'), findsOneWidget);
      expect(find.text('Export transactions (CSV)'), findsOneWidget);
      expect(find.text(BackupMessages.unencrypted), findsOneWidget);
      expect(find.byTooltip('Add transaction'), findsNothing);

      await goTo(tester, 'Budget');
      await goTo(tester, 'Settings');
      expect(files.leftoverCleanups, 1, reason: 'once per app start');
    });

    testWidgets('Back up data shares the backup file', (tester) async {
      await h.onboard(tester);
      await launch(tester);
      await goTo(tester, 'Settings');

      await h.tapText(tester, 'Back up data');
      final file = files.shared.single;
      expect(file.fileName, 'trakki-backup-2026-11-20.json');
      expect(file.mimeType, BackupFormat.jsonMimeType);
      expect(file.text, startsWith('{"format":"trakki-backup"'));
      expect(find.text(BackupMessages.backupReady), findsOneWidget);
    });

    testWidgets('a dismissed share sheet says nothing', (tester) async {
      await h.onboard(tester);
      await launch(tester);
      await goTo(tester, 'Settings');
      files.shareOutcome = ShareOutcome.dismissed;

      await h.tapText(tester, 'Back up data');
      expect(files.shared, hasLength(1));
      expect(find.text(BackupMessages.backupReady), findsNothing);
      expect(find.text(BackupMessages.backupFailed), findsNothing);
    });

    testWidgets('CSV: a message when empty, then the file', (tester) async {
      await h.onboard(tester);
      await launch(tester);
      await goTo(tester, 'Settings');

      await h.tapText(tester, 'Export transactions (CSV)');
      expect(find.text(BackupMessages.csvEmpty), findsOneWidget);
      expect(files.shared, isEmpty);

      await addExpense(tester);
      await h.tapText(tester, 'Export transactions (CSV)');
      final csv = files.shared.single;
      expect(csv.fileName, 'trakki-transactions-2026-11-20.csv');
      expect(csv.mimeType, BackupFormat.csvMimeType);
      expect(csv.bytes.take(3), [0xEF, 0xBB, 0xBF]);
      expect(csv.text, contains('2026-11-10,expense,Wants,150.00,Coffee'));
      expect(find.text(BackupMessages.csvReady), findsOneWidget);
    });

    testWidgets('a cancelled picker does nothing', (tester) async {
      await h.onboard(tester);
      await launch(tester);
      await goTo(tester, 'Settings');
      files.nextPick = null;

      await h.tapText(tester, 'Restore from backup');
      expect(files.picks, 1);
      expect(find.text('Restore backup'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('Nothing was changed'), findsNothing);
    });

    testWidgets('a bad file shows why, and changes nothing', (tester) async {
      await h.onboard(tester);
      await launch(tester);
      await goTo(tester, 'Settings');
      final before = await h.run(
        tester,
        () => h.db.select(h.db.categoriesTable).get(),
      );

      files.nextPick = 'My shopping list';
      await h.tapText(tester, 'Restore from backup');
      expect(
        find.text("This isn't a Trakki backup file. Nothing was changed."),
        findsOneWidget,
      );
      expect(find.text('Restore backup'), findsNothing);

      final newer = fullFile()..['schemaVersion'] = 99;
      files.nextPick = encode(newer);
      await h.tapText(tester, 'Restore from backup');
      expect(
        find.text(
          'This backup was made by a newer version of Trakki. Update the '
          'app, then try again.',
        ),
        findsOneWidget,
      );
      expect(
        await h.run(tester, () => h.db.select(h.db.categoriesTable).get()),
        before,
      );
    });

    testWidgets('restore: preview, back up first, then replace; every tab '
        'shows the restored data and today\'s period', (tester) async {
      await h.onboard(tester);
      await addExpense(tester, note: 'Old coffee');
      await launch(tester);

      // Move Budget (and so Activity) to an earlier period first.
      await goTo(tester, 'Budget');
      await tester.tap(find.byTooltip('Previous period').last);
      await h.settle(tester);
      expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);

      await goTo(tester, 'Settings');
      files.nextPick = _otherPhoneBackup();
      await h.tapText(tester, 'Restore from backup');

      expect(find.text('Restore backup'), findsOneWidget);
      expect(find.text('Made on Nov 20, 2026'), findsOneWidget);
      expect(find.text('Transactions'), findsOneWidget);
      expect(find.text('Categories'), findsWidgets);
      expect(find.text('Income sources'), findsWidgets);
      expect(find.text(BackupMessages.replaceWarning), findsOneWidget);

      await tapButton(tester, 'Back up current data first');
      expect(files.shared.single.fileName, 'trakki-backup-2026-11-20.json');
      expect(files.shared.single.text, contains('Old coffee'));
      expect(find.text('Restore backup'), findsOneWidget, reason: 'stays open');
      // Confirmed in the sheet; a snackbar would be hidden behind it.
      expect(find.text(BackupMessages.backupReady), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      await tapButton(tester, 'Replace all data');
      expect(find.text('Restore backup'), findsNothing);
      expect(find.text(BackupMessages.restored), findsOneWidget);

      await goTo(tester, 'Budget');
      expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
      expect(find.text('Groceries'), findsWidgets);
      expect(find.text('Commute'), findsNothing);

      await goTo(tester, 'Activity');
      expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Old coffee'), findsNothing);

      await goTo(tester, 'Home');
      // The received pay in the backup.
      expect(find.text('₱1,000.00'), findsWidgets);
    });
  });

  testWidgets('right after setup, a restore from Settings replaces '
      'everything setup saved', (tester) async {
    // Setup differs from the backup in every answer. With start day 25,
    // today is still in the October period, so today's period changes too.
    await launch(tester);
    await tapButton(tester, 'Skip');
    await tester.enterText(find.byType(TextField), 'Ben');
    await tapButton(tester, 'Continue');
    await h.tapText(tester, 'US Dollar');
    await tapButton(tester, 'Continue');
    await h.tapText(tester, '25');
    await tapButton(tester, 'Continue');
    await h.tapText(tester, '50/30/20');
    await tapButton(tester, 'Continue');
    await tapButton(tester, 'Continue');
    await tester.enterText(find.byType(TextField).at(0), 'Allowance');
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await tapButton(tester, 'Start tracking');
    await tapButton(tester, 'Go to Home');

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.textContaining(', Ben!'), findsOneWidget);
    await goTo(tester, 'Budget');
    expect(find.text('Oct 25 - Nov 24, 2026'), findsOneWidget);
    expect(find.text('Needs'), findsOneWidget);
    await goTo(tester, 'Settings');
    expect(find.text(r'USD · $'), findsOneWidget);
    expect(find.text('Day 25'), findsOneWidget);

    files.nextPick = _otherPhoneBackup();
    await h.tapText(tester, 'Restore from backup');
    await tapButton(tester, 'Replace all data');
    expect(find.text(BackupMessages.restored), findsOneWidget);
    expect(find.text('PHP · ₱'), findsOneWidget);
    expect(find.text('Day 3'), findsOneWidget);

    await goTo(tester, 'Budget');
    expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Internship'), findsOneWidget);
    for (final old in ['Needs', 'Wants', 'Savings', 'Allowance']) {
      expect(find.text(old), findsNothing, reason: old);
    }
    expect(find.textContaining(r'$'), findsNothing);

    await goTo(tester, 'Activity');
    expect(find.text('Lunch'), findsOneWidget);

    await goTo(tester, 'Home');
    expect(find.textContaining(', Ana!'), findsOneWidget);
    expect(find.textContaining('Ben'), findsNothing);
    expect(find.text('₱1,000.00'), findsWidgets);
    expect(find.textContaining(r'$'), findsNothing);

    // Every row in the database is the backup's own: nothing from setup is
    // left, not even soft-deleted, and nothing was added.
    final ids = await h.run(tester, () async {
      return {
        for (final table in BackupTables.all)
          table: [
            for (final row
                in await h.db
                    .customSelect('SELECT id FROM $table ORDER BY id')
                    .get())
              row.data['id'],
          ],
      };
    });
    final file = fullFile();
    expect(ids, {
      for (final table in BackupTables.all)
        table: [for (final row in rowsIn(file, table)) row['id']],
    });
  });
}
