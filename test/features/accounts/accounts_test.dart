import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/features/accounts/presentation/providers/account_providers.dart';
import 'package:trakki/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:trakki/features/accounts/presentation/widgets/account_amount.dart';
import 'package:trakki/features/accounts/presentation/widgets/account_sheet.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

/// The Accounts screen and its sheet (PRD 6.16), in the whole app.
void main() {
  late BudgetHarness h;

  setUp(() => h = BudgetHarness());

  /// Opens the Accounts screen from Home's Balance card.
  Future<void> launch(WidgetTester tester) async {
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
    await tester.tap(find.byType(BalanceCard));
    await h.settle(tester);
    expect(find.byType(AccountsScreen), findsOneWidget);
  }

  /// Every amount on the screen, the total first.
  List<String> amounts(WidgetTester tester) => [
    for (final m in tester.widgetList<MoneyText>(
      find.descendant(
        of: find.byType(AccountsScreen),
        matching: find.byType(MoneyText),
      ),
    ))
      m.formatter.format(m.money),
  ];

  Future<List<AccountCorrectionRow>> corrections(WidgetTester tester) =>
      h.run(tester, () => h.db.select(h.db.accountCorrectionsTable).get());

  bool saveEnabled(WidgetTester tester) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed !=
      null;

  final sheet = find.byType(AppSheetBody);

  testWidgets('empty: says what to do, and adding shows the total', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await h.logExpense(tester, 'Wants', 5000);
    await launch(tester);
    expect(find.text(AccountsScreen.emptyTitle), findsOneWidget);
    expect(find.text(AccountsScreen.emptyMessage), findsOneWidget);

    await h.tapText(tester, AccountsScreen.addLabel);
    expect(saveEnabled(tester), isFalse);
    await h.type(tester, 'Name', 'GCash');
    expect(saveEnabled(tester), isFalse, reason: 'no amount yet');
    await h.type(tester, 'Amount', '3500');
    await tester.tap(find.bySemanticsLabel('Device mobile'));
    await h.settle(tester);
    await h.tapText(tester, 'Save');

    expect(sheet, findsNothing);
    expect(find.text('Account added'), findsOneWidget);
    // Old transactions do not touch it.
    expect(amounts(tester), ['₱3,500.00', '₱3,500.00']);
    expect(find.byIcon(AppIcons.deviceMobile), findsOneWidget);
  });

  testWidgets('lists accounts oldest first under their total; editing the '
      'amount corrects it and logs nothing', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final cash = await h.addAccount(tester, 'Cash', 100000);
    await h.logExpense(tester, 'Wants', 25000, accountId: cash);
    await launch(tester);
    expect(amounts(tester), ['₱750.00', '₱750.00']);

    await h.tapText(tester, 'Cash');
    expect(find.text('Edit account'), findsOneWidget);
    expect(find.text(AccountSheet.correctionNote), findsOneWidget);
    expect(BudgetHarness.fieldText(tester, 'Amount'), '750.00');
    await h.type(tester, 'Amount', '900');
    await h.tapText(tester, 'Save');

    expect(amounts(tester), ['₱900.00', '₱900.00']);
    final saved = (await corrections(tester)).single;
    expect(saved.amountMinor, 15000);
    expect(saved.occurredOn, '2026-11-20');
    final logged = await h.run(
      tester,
      () => h.db.select(h.db.transactionsTable).get(),
    );
    expect(logged, hasLength(1));
  });

  testWidgets('renaming alone saves no correction', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await h.addAccount(tester, 'Cash', 100000);
    await launch(tester);
    await h.tapText(tester, 'Cash');
    await h.type(tester, 'Name', '');
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
    await h.type(tester, 'Name', 'Wallet');
    await h.tapText(tester, 'Save');

    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Saved changes'), findsOneWidget);
    expect(await corrections(tester), isEmpty);
  });

  testWidgets('below zero: a warning icon, and an empty field that is only '
      'saved when typed in', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final cash = await h.addAccount(tester, 'Cash', 0);
    await h.logExpense(tester, 'Wants', 25000, accountId: cash);
    await launch(tester);
    expect(amounts(tester), ['-₱250.00', '-₱250.00']);
    expect(
      find.descendant(
        of: find.byType(AccountAmount),
        matching: find.byIcon(AppIcons.warningOctagon),
      ),
      findsNWidgets(2),
    );

    await h.tapText(tester, 'Cash');
    expect(BudgetHarness.fieldText(tester, 'New amount'), '');
    expect(saveEnabled(tester), isTrue);
    await h.tapText(tester, 'Save');
    expect(await corrections(tester), isEmpty);

    await h.tapText(tester, 'Cash');
    await h.type(tester, 'New amount', '0');
    await h.tapText(tester, 'Save');
    expect(amounts(tester), ['₱0.00', '₱0.00']);
  });

  testWidgets('archiving asks first, takes the money out of the total, and '
      'restoring brings it back', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await h.addAccount(tester, 'Cash', 100000);
    await h.addAccount(tester, 'GCash', 35000);
    await launch(tester);
    // Cash and GCash were added in the same instant, so their order is by id.
    expect(amounts(tester).first, '₱1,350.00');

    await h.tapText(tester, 'GCash');
    await h.tapText(tester, 'Archive');
    expect(
      find.text(
        'Archive GCash? Its ₱350.00 leaves your Balance. Restoring brings '
        'it back.',
      ),
      findsOneWidget,
    );
    await h.tapText(tester, 'Archive');
    expect(amounts(tester), ['₱1,000.00', '₱1,000.00']);
    expect(find.text('1 archived'), findsOneWidget);
    expect(find.text('GCash'), findsNothing);

    await h.tapText(tester, '1 archived');
    await h.tapText(tester, 'Restore');
    expect(find.text('GCash restored'), findsOneWidget);
    expect(amounts(tester).first, '₱1,350.00');
    expect(find.text('1 archived'), findsNothing);
  });

  testWidgets('with only archived accounts there is no total', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final cash = await h.addAccount(tester, 'Cash', 100000);
    await h.run(
      tester,
      () => h.data.read(accountActionsProvider).archive(cash),
    );
    await launch(tester);
    expect(find.text(AccountsScreen.emptyTitle), findsOneWidget);
    expect(find.text('Total'), findsNothing);
    expect(find.text('1 archived'), findsOneWidget);
  });

  testWidgets('loading shows a spinner; an error says the data is safe', (
    tester,
  ) async {
    Future<void> pumpWith(AsyncValue<AccountsView> view) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [accountsViewProvider.overrideWithValue(view)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const AccountsScreen(),
          ),
        ),
      );
      unmountOnTearDown(tester);
      await tester.pump();
    }

    await pumpWith(const AsyncLoading());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await pumpWith(AsyncError(StateError('disk'), StackTrace.empty));
    expect(
      find.text(
        "We couldn't load your accounts. Your data is still on this phone.",
      ),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('long names and amounts at 2x text do not overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(320, 1400) * 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await h.onboard(tester);
    final name = 'Bank account ${'x' * 17}';
    final id = await h.addAccount(tester, name, 1);
    await h.logExpense(tester, 'Wants', 98765432, accountId: id);
    await launch(tester);
    expect(tester.takeException(), isNull);
    await h.tapText(tester, name);
    expect(tester.takeException(), isNull);
    expect(sheet, findsOneWidget);
  });
}
