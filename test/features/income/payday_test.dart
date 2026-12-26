import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/paydays.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:trakki/features/income/presentation/widgets/payday_card.dart';
import 'package:trakki/features/transactions/presentation/widgets/pay_sheet.dart';
import 'package:trakki/features/transactions/presentation/widgets/transaction_sheet.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';

import '../budget/budget_test_harness.dart';
import '../dashboard/dashboard_harness.dart';

/// Home's payday cards and the pay sheet (PRD 6.18), in the whole app.
///
/// Everything is set up on Nov 20, 2026 and the app opens on Dec 1, in the
/// same period (Nov 3 - Dec 2). So for the 15th and the 30th, Nov 30 is the
/// first payday the app asks about.
void main() {
  late DashboardHarness h;

  setUp(() => h = DashboardHarness());

  DateTime dec1() => DateTime.utc(2026, 12, 1, 12);
  DateTime dec2() => DateTime.utc(2026, 12, 2, 12);

  Future<String> addSource(
    WidgetTester tester, {
    String name = 'Salary',
    String? accountId,
    Paydays paydays = const Paydays.twice(15, 30),
    PayModel payModel = PayModel.fixed,
  }) => h.run(
    tester,
    () async =>
        (await h.data
                .read(incomeActionsProvider)
                .add(
                  IncomeSourceDraft(
                    name: name,
                    payModel: payModel,
                    amount: const Money(700000),
                    startsInPeriod: '2026-11',
                    paydays: paydays,
                    accountId: accountId,
                  ),
                ))
            .id,
  );

  /// GCash with ₱500, and the Salary that goes to it.
  Future<String> salaryIntoGcash(WidgetTester tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    final gcash = await h.addAccount(tester, 'GCash', 50000);
    await addSource(tester, accountId: gcash);
    return gcash;
  }

  Finder button(String label) => find.widgetWithText(AppButton, label);
  Finder chip(String label) => find.widgetWithText(AppChoiceChip, label);

  bool saveEnabled(WidgetTester tester) =>
      tester.widget<AppButton>(button('Save')).onPressed != null;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.last);
    await tester.tap(finder.last);
    await h.settle(tester);
  }

  /// Home's income and balance, in centavos.
  (int, int?) home(WidgetTester tester) {
    final balance = tester
        .widget<BalanceCard>(find.byType(BalanceCard))
        .balance;
    return (balance.income.minor, balance.total?.minor);
  }

  Future<List<TransactionRow>> live(WidgetTester tester) => h.run(
    tester,
    () async => [
      for (final r in await h.db.select(h.db.transactionsTable).get())
        if (r.deletedAt == null) r,
    ],
  );

  testWidgets('one tap receives the pay; deleting it on Activity brings the '
      'card back', (tester) async {
    await salaryIntoGcash(tester);
    await h.launch(tester, clock: dec1);

    expect(find.byType(PaydayCard), findsOneWidget);
    expect(find.text('Payday Nov 30, 2026'), findsOneWidget);
    expect(find.text('To GCash'), findsOneWidget);
    double top(Type t) => tester.getTopLeft(find.byType(t)).dy;
    expect(top(GettingStartedCard), lessThan(top(PaydayCard)));
    expect(top(PaydayCard), lessThan(top(BalanceCard)));
    expect(home(tester), (0, 50000));

    await tap(tester, button('Received'));
    expect(find.text(PaydayCard.receivedMessage), findsOneWidget);
    expect(find.byType(PaydayCard), findsNothing);
    expect(home(tester), (700000, 750000));

    await h.goTo(tester, 'Activity');
    expect(find.text('Pay · Nov 30, 2026'), findsOneWidget);
    await h.tapText(tester, 'Salary');
    expect(find.text('Edit pay'), findsOneWidget);
    await tap(tester, button('Delete'));
    expect(
      find.text(
        'Delete this pay? ₱7,000.00 leaves GCash. Home asks about this '
        'payday again.',
      ),
      findsOneWidget,
    );
    await tap(tester, button('Delete'));

    await h.goTo(tester, 'Home');
    expect(find.byType(PaydayCard), findsOneWidget);
    expect(home(tester), (0, 50000));
  });

  testWidgets('the sheet can change the amount, and Budget keeps its plan', (
    tester,
  ) async {
    await salaryIntoGcash(tester);
    await h.launch(tester, clock: dec1);

    await h.tapText(tester, 'Payday Nov 30, 2026');
    expect(find.text('Receive pay'), findsOneWidget);
    expect(BudgetHarness.fieldText(tester, 'Date received'), 'Nov 30, 2026');
    expect(find.text(PaySheet.budgetNote('₱7,000.00')), findsNothing);
    await h.type(tester, 'Amount', '6800');
    expect(find.text(PaySheet.budgetNote('₱7,000.00')), findsOneWidget);
    await tap(tester, button('Save'));

    expect(home(tester), (680000, 730000));
    await h.goTo(tester, 'Budget');
    expect(find.text('₱14,000.00'), findsWidgets);
    expect(find.text('₱20,800.00'), findsNothing);
  });

  testWidgets('"Not yet" lasts until the next day, also after a restart', (
    tester,
  ) async {
    await salaryIntoGcash(tester);
    await h.launch(tester, clock: dec1);
    await tap(tester, button('Not yet'));
    expect(find.byType(PaydayCard), findsNothing);
    expect(home(tester), (0, 50000));
    await h.close(tester);

    await h.launch(tester, clock: dec1);
    expect(find.byType(PaydayCard), findsNothing);
    await h.close(tester);

    await h.launch(tester, clock: dec2);
    expect(find.byType(PaydayCard), findsOneWidget);
  });

  testWidgets('"Skip this payday" asks first, then never asks again', (
    tester,
  ) async {
    await salaryIntoGcash(tester);
    await h.launch(tester, clock: dec1);
    await h.tapText(tester, 'Payday Nov 30, 2026');
    await tap(tester, button(PaySheet.skipLabel));
    expect(find.text(PaySheet.skipQuestion), findsOneWidget);
    await tap(tester, button('Skip'));
    expect(find.byType(PaydayCard), findsNothing);
    expect(await live(tester), isEmpty);
    await h.close(tester);

    await h.launch(tester, clock: dec2);
    expect(find.byType(PaydayCard), findsNothing);
  });

  testWidgets('several cards: the two oldest, then a button for the rest', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await addSource(tester, name: 'C', paydays: const Paydays.once(30));
    await addSource(tester, name: 'A', paydays: const Paydays.once(25));
    await addSource(tester, name: 'B', paydays: const Paydays.once(28));
    await h.launch(tester, clock: dec1);

    List<String> shown() => [
      for (final c in tester.widgetList<PaydayCard>(find.byType(PaydayCard)))
        c.payday.source.name,
    ];
    expect(shown(), ['A', 'B']);
    await h.tapText(tester, PaydayCards.showMoreLabel(1));
    expect(shown(), ['A', 'B', 'C']);

    // With no account at all, one tap still counts it as received.
    await tap(tester, button('Received').first);
    expect(shown(), ['B', 'C']);
    expect((await live(tester)).single.accountId, isNull);
  });

  testWidgets('no account chosen, or an archived one: the sheet asks', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await h.addAccount(tester, 'GCash', 50000);
    final old = await h.addAccount(tester, 'BPI', 0);
    await addSource(tester, name: 'A', paydays: const Paydays.once(25));
    await addSource(
      tester,
      name: 'B',
      paydays: const Paydays.once(30),
      accountId: old,
    );
    await h.run(tester, () => h.data.read(accountActionsProvider).archive(old));
    await h.launch(tester, clock: dec1);
    expect(find.text(PaydayCard.noAccount), findsOneWidget);
    expect(find.text('BPI is archived'), findsOneWidget);

    await tester.tap(button('Received').first);
    await h.settle(tester);
    expect(find.text('Receive pay'), findsOneWidget);
    expect(find.text(PaySheet.chooseAccount), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
    await tap(tester, chip('None'));
    await tap(tester, button('Save'));
    expect(home(tester), (700000, 50000));

    await tap(tester, button('Received'));
    expect(chip('BPI'), findsNothing);
    await tap(tester, chip('GCash'));
    await tap(tester, button('Save'));
    expect(home(tester), (1400000, 750000));
  });

  testWidgets('an account corrected since the payday is never raised twice', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    // Added on the payday itself, maybe with the pay already in it.
    final gcash = await h.addAccount(tester, 'GCash', 750000);
    await addSource(tester, accountId: gcash, paydays: const Paydays.once(20));
    await h.launch(tester);

    const question = "Does GCash's amount already include this pay?";
    await tap(tester, button('Received'));
    expect(find.text(question), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
    await tap(tester, chip('No'));
    expect(saveEnabled(tester), isTrue);
    await tap(tester, chip('Yes'));
    expect(find.text(PaySheet.staysSame), findsOneWidget);
    await tap(tester, button('Save'));

    expect(home(tester), (700000, 750000));
    expect(find.byType(PaydayCard), findsNothing);
  });

  testWidgets('no workdays yet: no amount, and the sheet asks for it', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await addSource(tester, payModel: PayModel.perDay);
    await h.launch(tester, clock: dec1);
    expect(find.text(PaydayCard.noAmount), findsOneWidget);
    await tap(tester, button('Received'));
    expect(find.text('Receive pay'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
  });

  group('from the Add button', () {
    Future<void> openIncome(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Add transaction'));
      await h.settle(tester);
      await h.type(tester, 'Amount', '6500');
      await h.tapText(tester, 'Income');
    }

    testWidgets('income asks where it is from before it can be saved', (
      tester,
    ) async {
      await salaryIntoGcash(tester);
      await h.launch(tester, clock: dec1);
      await openIncome(tester);
      expect(find.text(TransactionSheet.sourceLabel), findsOneWidget);
      expect(find.text(TransactionSheet.chooseSource), findsOneWidget);
      expect(saveEnabled(tester), isFalse);

      await tap(tester, chip(TransactionSheet.otherSource));
      expect(BudgetHarness.fieldText(tester, 'Amount'), '6,500.00');
      await tap(tester, button('Save'));
      final row = (await live(tester)).single;
      expect((row.incomeSourceId, row.payday), (null, null));
      // A gift settles nothing.
      expect(find.byType(PaydayCard), findsOneWidget);
    });

    testWidgets('early pay keeps the typed amount, and that payday never '
        'asks', (tester) async {
      await salaryIntoGcash(tester);
      await h.launch(tester); // Nov 20
      expect(find.byType(PaydayCard), findsNothing);
      await openIncome(tester);
      await tap(tester, chip('Salary'));
      // The next payday, and the one missed before the update.
      expect(chip('Nov 30, 2026'), findsOneWidget);
      expect(
        tester.widget<AppChoiceChip>(chip('Nov 30, 2026')).selected,
        isTrue,
      );
      expect(BudgetHarness.fieldText(tester, 'Date received'), 'Nov 20, 2026');
      await tap(tester, chip('No')); // GCash was added today
      await tap(tester, button('Save'));

      final row = (await live(tester)).single;
      expect(
        (row.amountMinor, row.payday, row.occurredOn),
        (650000, '2026-11-30', '2026-11-20'),
      );
      expect(home(tester), (650000, 700000));
      await h.close(tester);
      await h.launch(tester, clock: dec1);
      expect(find.byType(PaydayCard), findsNothing);
    });

    testWidgets('no set date: received from here, and nothing asks', (
      tester,
    ) async {
      h.useTallPhone(tester);
      await h.onboard(tester, income: null);
      await addSource(tester, paydays: Paydays.none);
      await h.launch(tester, clock: dec1);
      expect(find.byType(PaydayCard), findsNothing);
      await openIncome(tester);
      await tap(tester, chip('Salary'));
      expect(find.text('Payday'), findsNothing);
      await tap(tester, button('Save'));
      final row = (await live(tester)).single;
      expect(row.incomeSourceId, isNotNull);
      expect(row.payday, isNull);
      expect(home(tester), (650000, null));
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('nothing overflows at 2x text on a small ${brightness.name} '
        'phone', (tester) async {
      await salaryIntoGcash(tester);
      tester.view.physicalSize = const Size(320, 3000) * 3;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await h.launch(tester, clock: dec1);
      expect(find.byType(PaydayCard), findsOneWidget);
      expect(tester.takeException(), isNull);
      await h.tapText(tester, 'Payday Nov 30, 2026');
      expect(find.text('Receive pay'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
