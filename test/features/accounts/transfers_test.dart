import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/transfer.dart';
import 'package:trakki/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:trakki/features/accounts/presentation/widgets/transfer_sheet.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/transactions/presentation/widgets/activity_filter_bar.dart';
import 'package:trakki/features/transactions/presentation/widgets/transfer_tile.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';
import 'package:trakki/shared/widgets/display/transaction_tile.dart';
import 'package:trakki/shared/widgets/inputs/account_picker.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

/// Transfers in the whole app: the sheet, Activity, and everything they must
/// not change. Today is Nov 20, 2026, in the period Nov 3 - Dec 2.
void main() {
  late BudgetHarness h;
  late Map<String, String> ids;

  setUp(() => h = BudgetHarness());

  /// The app with Cash ₱1,000.00 and GCash ₱500.00, of which ₱100.00 is
  /// spent, so GCash is the last account used.
  Future<void> launch(WidgetTester tester, {bool bank = false}) async {
    await h.onboard(tester);
    ids = {
      'Cash': await h.addAccount(tester, 'Cash', 100000),
      'GCash': await h.addAccount(tester, 'GCash', 50000),
      if (bank) 'BPI': await h.addAccount(tester, 'BPI', 0),
    };
    await h.logExpense(tester, 'Wants', 10000, accountId: ids['GCash']);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<void> goTo(WidgetTester tester, String tab) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  Future<void> openAccounts(WidgetTester tester) async {
    await goTo(tester, 'Home');
    await tester.tap(find.byType(BalanceCard));
    await h.settle(tester);
  }

  final transferButton = find.widgetWithText(
    AppButton,
    AccountsScreen.transferLabel,
  );
  final sheet = find.byType(AppSheetBody);

  Future<void> openSheet(WidgetTester tester) async {
    await openAccounts(tester);
    await tester.tap(transferButton);
    await h.settle(tester);
    expect(sheet, findsOneWidget);
  }

  Future<void> move(
    WidgetTester tester,
    String from,
    String to,
    int minor, {
    int dayOfNovember = 15,
  }) async {
    await h.run(
      tester,
      () => h.data
          .read(transferActionsProvider)
          .add(
            TransferDraft(
              fromId: ids[from],
              toId: ids[to],
              amount: Money(minor),
              occurredOn: DateTime.utc(2026, 11, dayOfNovember),
            ),
          ),
    );
    await h.settle(tester);
  }

  Future<List<TransferRow>> rows(WidgetTester tester) =>
      h.run(tester, () => h.db.select(h.db.transfersTable).get());

  Finder picker(String label) =>
      find.byWidgetPredicate((w) => w is AccountPicker && w.label == label);

  Finder chip(String label, String account) => find.descendant(
    of: picker(label),
    matching: find.widgetWithText(AppChoiceChip, account),
  );

  Future<void> pick(WidgetTester tester, String label, String account) async {
    await tester.tap(chip(label, account));
    await h.settle(tester);
  }

  String? chosen(WidgetTester tester, String label) {
    final id = tester.widget<AccountPicker>(picker(label)).selectedId;
    return {for (final e in ids.entries) e.value: e.key}[id];
  }

  Set<String> offered(WidgetTester tester, String label) => {
    for (final a in tester.widget<AccountPicker>(picker(label)).choices) a.name,
  };

  bool saveEnabled(WidgetTester tester) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed !=
      null;

  /// Every amount on the screen, in order.
  List<String> amounts(WidgetTester tester) => [
    for (final m in tester.widgetList<MoneyText>(find.byType(MoneyText)))
      m.formatter.format(m.money),
  ];

  testWidgets('the button needs two active accounts', (tester) async {
    h.useTallPhone(tester);
    await launch(tester);
    await openAccounts(tester);
    expect(transferButton, findsOneWidget);

    await h.run(
      tester,
      () => h.data.read(accountActionsProvider).archive(ids['Cash']!),
    );
    await h.settle(tester);
    expect(transferButton, findsNothing);
    expect(find.text(AccountsScreen.addLabel), findsOneWidget);
  });

  testWidgets('with two accounts both are filled in; saving moves the money '
      'and keeps the total', (tester) async {
    h.useTallPhone(tester);
    await launch(tester);
    await openSheet(tester);
    expect(chosen(tester, 'From'), 'GCash');
    expect(chosen(tester, 'To'), 'Cash');
    expect(offered(tester, 'To'), {'Cash'});
    expect(find.text('Nov 20, 2026'), findsOneWidget);
    expect(saveEnabled(tester), isFalse, reason: 'no amount yet');

    // From on the To account swaps the two.
    await pick(tester, 'From', 'Cash');
    expect(chosen(tester, 'From'), 'Cash');
    expect(chosen(tester, 'To'), 'GCash');

    await h.type(tester, 'Amount', '250.50');
    expect(find.textContaining('will go to'), findsNothing);
    await h.tapText(tester, 'Save');
    expect(sheet, findsNothing);
    expect(find.text('Transferred'), findsOneWidget);

    final saved = (await rows(tester)).single;
    expect(saved.fromAccountId, ids['Cash']);
    expect(saved.toAccountId, ids['GCash']);
    expect(saved.amountMinor, 25050);
    expect(saved.occurredOn, '2026-11-20');
    expect(amounts(tester).first, '₱1,400.00');
    expect(amounts(tester).skip(1).toSet(), {'₱749.50', '₱650.50'});
  });

  testWidgets('with three accounts To starts empty and must be chosen', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await launch(tester, bank: true);
    await openSheet(tester);
    await h.type(tester, 'Amount', '10');
    expect(chosen(tester, 'From'), 'GCash');
    expect(chosen(tester, 'To'), isNull);
    expect(offered(tester, 'To'), {'Cash', 'BPI'});
    expect(find.text('Choose an account.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);

    await pick(tester, 'To', 'BPI');
    expect(find.text('Choose an account.'), findsNothing);
    expect(saveEnabled(tester), isTrue);

    // Another From leaves To alone.
    await pick(tester, 'From', 'Cash');
    expect(chosen(tester, 'To'), 'BPI');
  });

  testWidgets('more than the account holds: says where it goes, and saves', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await launch(tester);
    await openSheet(tester);
    await h.type(tester, 'Amount', '400');
    expect(find.textContaining('will go to'), findsNothing);
    await h.type(tester, 'Amount', '600');
    expect(find.text('GCash will go to -₱200.00.'), findsOneWidget);
    await h.tapText(tester, 'Save');
    expect(amounts(tester).toSet(), {'₱1,400.00', '₱1,600.00', '-₱200.00'});
    expect(amounts(tester).first, '₱1,400.00');
  });

  testWidgets('nothing on Home, Budget, or Insights changes, also when one '
      'side is archived later', (tester) async {
    h.useTallPhone(tester);
    await launch(tester);

    Future<Map<String, List<String>>> everything() async {
      final result = <String, List<String>>{};
      for (final tab in ['Home', 'Budget', 'Insights']) {
        await goTo(tester, tab);
        result[tab] = amounts(tester);
      }
      await goTo(tester, 'Home');
      result['pill'] = [
        for (final t in tester.widgetList<Text>(
          find.textContaining('this period'),
        ))
          t.data ?? '',
      ];
      result['recent'] = [
        for (final t in tester.widgetList<TransactionTile>(
          find.byType(TransactionTile),
        ))
          t.transaction.id,
      ];
      return result;
    }

    final before = await everything();
    expect(before['Home'], contains('₱1,400.00'));
    expect(before['pill'], isNotEmpty);
    expect(before['recent'], hasLength(1));

    await move(tester, 'GCash', 'Cash', 45000);
    expect(await everything(), before);
    expect(find.byType(TransferTile), findsNothing);

    // Cash now holds ₱1,450.00 and leaves the Balance with it. The pill
    // still counts only the ₱100.00 spent.
    await h.run(
      tester,
      () => h.data.read(accountActionsProvider).archive(ids['Cash']!),
    );
    await h.settle(tester);
    final after = await everything();
    expect(after['pill'], before['pill']);
    expect(after['Budget'], before['Budget']);
    expect(after['Insights'], before['Insights']);
    expect(after['Home'], [
      for (final amount in before['Home']!)
        amount == '₱1,400.00' ? '-₱50.00' : amount,
    ]);
  });

  testWidgets('Activity: a row with no sign, its own chip, and no totals', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await launch(tester);
    await goTo(tester, 'Activity');
    final filter = find.descendant(
      of: find.byType(ActivityFilterBar),
      matching: find.text(ActivityFilterBar.transfersLabel),
    );
    expect(filter, findsNothing);

    await move(tester, 'GCash', 'Cash', 25000);
    expect(filter, findsOneWidget);
    final tile = find.byType(TransferTile);
    Finder inTile(String text) =>
        find.descendant(of: tile, matching: find.text(text));
    expect(inTile('GCash to Cash'), findsOneWidget);
    expect(inTile('Transfer · Nov 15, 2026'), findsOneWidget);
    expect(inTile('₱250.00'), findsOneWidget);
    // Spent is still only the ₱100.00 expense.
    expect(find.text('Spent'), findsOneWidget);
    expect(find.text('₱100.00'), findsOneWidget);

    await tester.tap(filter);
    await h.settle(tester);
    expect(tile, findsOneWidget);
    expect(find.byType(TransactionTile), findsNothing);
    expect(find.text('Spent'), findsNothing);

    // The row scrolls sideways, so this chip can start off screen.
    final wants = find.descendant(
      of: find.byType(ActivityFilterBar),
      matching: find.text('Wants'),
    );
    await tester.ensureVisible(wants);
    await tester.pump();
    await tester.tap(wants);
    await h.settle(tester);
    expect(tile, findsNothing);
    expect(find.byType(TransactionTile), findsOneWidget);

    // A rename shows on the old transfer at once.
    await h.tapText(tester, 'All');
    await h.run(
      tester,
      () => h.data
          .read(accountActionsProvider)
          .edit(ids['Cash']!, name: 'Wallet', iconKey: AccountIconKeys.wallet),
    );
    await h.settle(tester);
    expect(inTile('GCash to Wallet'), findsOneWidget);
  });

  testWidgets('a tap edits it: the old transfer is taken out before the '
      'warning; delete asks first', (tester) async {
    h.useTallPhone(tester);
    await launch(tester);
    await move(tester, 'GCash', 'Cash', 30000);
    await goTo(tester, 'Activity');
    await tester.tap(find.byType(TransferTile));
    await h.settle(tester);
    expect(find.text('Edit transfer'), findsOneWidget);
    expect(BudgetHarness.fieldText(tester, 'Amount'), '300.00');
    expect(find.text('Nov 15, 2026'), findsWidgets);
    expect(find.textContaining('is archived'), findsNothing);

    // GCash holds ₱100.00 now, but ₱400.00 without this transfer.
    await h.type(tester, 'Amount', '400');
    expect(find.textContaining('will go to'), findsNothing);
    await h.type(tester, 'Amount', '401');
    expect(find.text('GCash will go to -₱1.00.'), findsOneWidget);
    await h.tapText(tester, 'Save');
    expect(find.text('Saved changes'), findsOneWidget);
    expect((await rows(tester)).single.amountMinor, 40100);

    await tester.tap(find.byType(TransferTile));
    await h.settle(tester);
    await h.tapText(tester, 'Delete');
    expect(find.text(TransferSheet.deleteQuestion), findsOneWidget);
    await h.tapText(tester, 'Keep it');
    expect((await rows(tester)).single.deletedAt, isNull);
    await h.tapText(tester, 'Delete');
    await h.tapText(tester, 'Delete');
    expect(find.text('Deleted'), findsOneWidget);
    expect(find.byType(TransferTile), findsNothing);
    expect((await rows(tester)).single.deletedAt, isNotNull);
  });

  testWidgets('an archived account stays on its transfer, and the sheet says '
      'the Balance will change', (tester) async {
    h.useTallPhone(tester);
    await launch(tester, bank: true);
    await move(tester, 'GCash', 'BPI', 30000);
    await h.run(
      tester,
      () => h.data.read(accountActionsProvider).archive(ids['BPI']!),
    );
    await h.settle(tester);

    // Not offered for a new one.
    await openSheet(tester);
    expect(offered(tester, 'From'), {'Cash', 'GCash'});
    AppBottomSheet.close(tester.element(sheet));
    await h.settle(tester);

    await goTo(tester, 'Activity');
    expect(find.text('GCash to BPI'), findsOneWidget);
    await tester.tap(find.byType(TransferTile));
    await h.settle(tester);
    const note = 'BPI is archived, so changing this changes your Balance.';
    expect(chosen(tester, 'To'), 'BPI');
    expect(find.text(note), findsOneWidget);
    await h.type(tester, 'Amount', '200');
    await h.tapText(tester, 'Save');
    expect((await rows(tester)).single.amountMinor, 20000);

    await tester.tap(find.byType(TransferTile));
    await h.settle(tester);
    await h.tapText(tester, 'Delete');
    expect(find.textContaining(note), findsOneWidget);
  });

  testWidgets('long names at 2x text fit a small phone', (tester) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(320, 1400) * 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await h.onboard(tester);
    final a = 'Savings account ${'x' * 14}';
    final b = 'Payroll account ${'y' * 14}';
    ids = {
      a: await h.addAccount(tester, a, 1),
      b: await h.addAccount(tester, b, 1),
    };
    await move(tester, a, b, 98765432);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
    await openSheet(tester);
    await h.type(tester, 'Amount', '999999');
    expect(find.textContaining('will go to'), findsOneWidget);
    expect(tester.takeException(), isNull);
    AppBottomSheet.close(tester.element(sheet));
    await h.settle(tester);
    await goTo(tester, 'Activity');
    expect(find.byType(TransferTile), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
