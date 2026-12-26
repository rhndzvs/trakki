import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/calculators/dashboard_range.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/paydays.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';

import '../../domain/backup/backup_fixtures.dart';
import '../../support/app_test_cleanup.dart';
import '../../support/fake_backup_file_service.dart';
import '../../support/open_settings.dart';
import '../budget/budget_test_harness.dart';

/// Every sheet opens above the whole tab shell: the scrim covers the Add
/// button and the tab bar, and closing it leaves the screen as it was.
void main() {
  late BudgetHarness h;
  late FakeBackupFileService files;
  late Map<String, int> accounts;
  late bool payday;

  setUp(() {
    payday = false;
    accounts = {};
    h = BudgetHarness();
    files = FakeBackupFileService();
  });

  final addButton = find.byTooltip('Add transaction');
  final tabBar = find.byType(NavigationBar);
  final sheet = find.byType(AppSheetBody);

  /// The whole app on Home, with one expense so Insights shows its chips.
  Future<void> launch(WidgetTester tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    for (final MapEntry(key: name, value: minor) in accounts.entries) {
      await h.addAccount(tester, name, minor);
    }
    if (payday) {
      await h.run(
        tester,
        () => h.data
            .read(incomeActionsProvider)
            .add(
              const IncomeSourceDraft(
                name: 'Salary',
                payModel: PayModel.fixed,
                amount: Money(700000),
                startsInPeriod: '2026-11',
                paydays: Paydays.once(20), // today
              ),
            ),
      );
    }
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              type: TransactionType.expense,
              amount: const Money(15000),
              occurredOn: DateTime.utc(2026, 11, 10),
              categoryId: wants,
              note: 'Coffee',
            ),
          ),
    );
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
    await tester.tap(find.descendant(of: tabBar, matching: find.text(tab)));
    await h.settle(tester);
  }

  /// Per sheet: the tab (or Settings), the texts to tap in order (none means
  /// the Add button), the sheet's title, and whether the screen has an Add
  /// button.
  final sheets = <String, (String, List<String>, String, bool)>{
    'add transaction': ('Home', [], 'Add expense', true),
    'account': (
      'Home',
      ['Add your accounts', 'Add account'],
      'Add account',
      false,
    ),
    'transfer': ('Home', ['₱30.00', 'Transfer'], 'Transfer', false),
    'pay': ('Home', ['Payday Nov 20, 2026'], 'Receive pay', true),
    'custom range': ('Insights', ['Custom'], 'Custom range', false),
    'allocation': ('Budget', ['Wants'], 'Wants', true),
    'edit transaction': ('Activity', ['Coffee'], 'Edit expense', true),
    'currency': ('Settings', ['Currency'], 'Currency', false),
    'month start': ('Settings', ['Month starts on'], 'Month starts on', false),
    'restore': ('Settings', ['Restore from backup'], 'Restore backup', false),
    'income source': (
      'Settings',
      ['Income sources', 'Add income source'],
      'Add income source',
      false,
    ),
    'category': (
      'Settings',
      ['Categories', 'Add category'],
      'Add category',
      false,
    ),
  };

  for (final MapEntry(key: name, value: (tab, taps, title, hasAdd))
      in sheets.entries) {
    testWidgets('the $name sheet covers the Add button and tab bar, and '
        'closes alone', (tester) async {
      if (name == 'transfer') {
        // Only with two accounts is there anything to transfer.
        accounts = {'Cash': 1000, 'GCash': 2000};
      }
      payday = name == 'pay';
      await launch(tester);
      files.nextPick = encode(fullFile());
      await goTo(tester, tab);
      for (final text in taps.take(taps.isEmpty ? 0 : taps.length - 1)) {
        await h.tapText(tester, text);
      }

      Future<void> open() async {
        if (taps.isEmpty) {
          await tester.tap(addButton);
          await h.settle(tester);
        } else {
          await h.tapText(tester, taps.last);
        }
        expect(tester.widget<AppSheetBody>(sheet).title, title);
        expect(addButton.hitTestable(), findsNothing);
        expect(tabBar.hitTestable(), findsNothing);
      }

      void expectScreenBack() {
        expect(sheet, findsNothing);
        expect(addButton.hitTestable(), hasAdd ? findsOneWidget : findsNothing);
        expect(tabBar.hitTestable(), findsOneWidget);
        if (taps.isNotEmpty) {
          expect(find.text(taps.last), findsWidgets);
        }
      }

      await open();
      await tester.tapAt(const Offset(20, 20)); // the scrim
      await h.settle(tester);
      expectScreenBack();

      await open();
      await tester.binding.handlePopRoute(); // Android's Back
      await h.settle(tester);
      expectScreenBack();
    });
  }

  testWidgets('a saved transaction says so above the tab bar; the date picker '
      'opens above the sheet', (tester) async {
    await launch(tester);
    await tester.tap(addButton);
    await h.settle(tester);
    await h.type(tester, 'Amount', '12');
    await tester.tap(find.widgetWithText(AppChoiceChip, 'Wants'));
    await h.settle(tester);

    await tester.tap(BudgetHarness.field('Date'));
    await h.settle(tester);
    expect(find.byType(DatePickerDialog).hitTestable(), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('15'),
      ),
    );
    await tester.tap(find.text('OK'));
    await h.settle(tester);
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(sheet, findsOneWidget);
    expect(find.text('Nov 15, 2026'), findsOneWidget);

    await h.tapText(tester, 'Save');
    expect(sheet, findsNothing);
    expect(find.text('Added').hitTestable(), findsOneWidget);
    expect(
      tester.getRect(find.text('Added')).bottom,
      lessThan(tester.getRect(tabBar).top),
    );
    final rows = await h.run(
      tester,
      () => h.db.select(h.db.transactionsTable).get(),
    );
    expect(
      rows.singleWhere((r) => r.amountMinor == 1200).occurredOn,
      '2026-11-15',
    );
  });

  testWidgets('a settings sheet returns its message for the snackbar', (
    tester,
  ) async {
    await launch(tester);
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Currency');
    await h.tapText(tester, 'US Dollar');
    expect(sheet, findsNothing);
    expect(find.text('Currency set to USD').hitTestable(), findsOneWidget);
  });

  testWidgets('the custom range sheet returns the chosen range', (
    tester,
  ) async {
    await launch(tester);
    await goTo(tester, 'Insights');
    await h.tapText(tester, 'Custom');
    await tester.tap(find.byTooltip('Previous period').first);
    await h.settle(tester);
    await h.tapText(tester, 'Save');

    expect(sheet, findsNothing);
    final range = ProviderScope.containerOf(tester.element(tabBar))
        .read(dashboardRangeProvider);
    expect(
      range,
      isA<CustomRange>()
          .having((r) => r.fromKey, 'from', '2026-10')
          .having((r) => r.toKey, 'to', '2026-11'),
    );
  });

  testWidgets('Save stays above the keyboard', (tester) async {
    await launch(tester);
    tester.view.physicalSize = const Size(1080, 2400); // 360 × 800 dp
    await h.settle(tester);
    await tester.tap(addButton);
    await h.settle(tester);
    await tester.showKeyboard(BudgetHarness.field('Amount'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 900); // 300 dp
    await h.settle(tester);

    final save = find.widgetWithText(AppButton, 'Save');
    expect(save.hitTestable(), findsOneWidget);
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(500));
    expect(BudgetHarness.field('Amount').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
