import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/where_it_went_card.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

/// ₱14,000 a month, the PRD 6.5 income without needing workdays.
const _salary = IncomeDraft(
  name: 'Salary',
  payModel: PayModel.fixed,
  amount: Money(1400000),
);

const _sixFigures = IncomeDraft(
  name: 'Salary',
  payModel: PayModel.fixed,
  amount: Money(98765432),
);

/// The Balance card on Home (PRD 6.12), in the whole app.
void main() {
  late BudgetHarness h;

  // Whether amounts fit depends on the real font.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  // Today is Nov 20, 2026; with start day 3 the period is Nov 3 - Dec 2.
  setUp(() => h = BudgetHarness());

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
  }

  Finder inCard(Finder f) =>
      find.descendant(of: find.byType(BalanceCard), matching: f);

  /// The card's amounts in order: balance, income, expenses. No balance
  /// without an account.
  void expectAmounts(WidgetTester tester, List<String> amounts) {
    final shown = tester
        .widgetList<MoneyText>(inCard(find.byType(MoneyText)))
        .map((m) => m.formatter.format(m.money));
    expect(shown, amounts);
  }

  testWidgets('shows the accounts over income and expenses, and updates in '
      'place', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    final cash = await h.addAccount(tester, 'Cash', 500000);
    await h.addAccount(tester, 'GCash', 100050);
    await launch(tester);

    expect(inCard(find.text('Balance')), findsOneWidget);
    expect(inCard(find.text('Income')), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.trendUp)), findsOneWidget);
    expect(inCard(find.text('Expenses')), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.trendDown)), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsNothing);
    // Adding accounts is not a change.
    expect(find.byType(BalancePill), findsNothing);
    expectAmounts(tester, ['₱6,000.50', '₱14,000.00', '₱0.00']);

    await h.logExpense(tester, 'Wants', 35000, accountId: cash);
    expectAmounts(tester, ['₱5,650.50', '₱14,000.00', '₱350.00']);

    // With no account it only counts as an expense.
    await h.logExpense(tester, 'Wants', 10000);
    expectAmounts(tester, ['₱5,650.50', '₱14,000.00', '₱450.00']);

    // Money saved stays in the balance.
    await h.logExpense(tester, 'Savings', 100000);
    expectAmounts(tester, ['₱5,650.50', '₱14,000.00', '₱450.00']);
  });

  testWidgets('onsite days count as an expense but move no account', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await h.addAccount(tester, 'Cash', 500000);
    final commute = await h.categoryId(tester, 'Commute');
    await h.run(
      tester,
      () => h.data
          .read(allocationRepositoryProvider)
          .setUnits('2026-11', commute, 8),
    );
    await launch(tester);
    expectAmounts(tester, ['₱5,000.00', '₱14,000.00', '₱1,760.00']);
  });

  testWidgets('sits between getting started and "Where it went", and is the '
      'only big number', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await h.addAccount(tester, 'Cash', 500000);
    await launch(tester);

    double top(Type t) => tester.getTopLeft(find.byType(t)).dy;
    expect(top(GettingStartedCard), lessThan(top(BalanceCard)));
    expect(top(BalanceCard), lessThan(top(WhereItWentCard)));

    final big = tester
        .widgetList<MoneyText>(find.byType(MoneyText))
        .where((m) => m.style == AppTextStyles.display);
    expect(big.single.money, const Money(500000));
  });

  testWidgets('below zero: a minus and an icon', (tester) async {
    final semantics = tester.ensureSemantics();
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    final cash = await h.addAccount(tester, 'Cash', 100000);
    await h.logExpense(tester, 'Wants', 132000, accountId: cash);
    await launch(tester);

    expectAmounts(tester, ['-₱320.00', '₱14,000.00', '₱1,320.00']);
    expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsOneWidget);
    expect(inCard(find.text('▼ ₱1,320.00 this period')), findsOneWidget);
    expect(
      tester.getSemantics(inCard(find.text('-₱320.00'))),
      isSemantics(label: '${BalanceCard.belowZeroLabel}\n-₱320.00'),
    );
    expect(
      tester.getSemantics(inCard(find.text('Expenses'))),
      isSemantics(label: 'Expenses\n₱1,320.00'),
    );
    semantics.dispose();
  });

  testWidgets('the balance carries over from earlier periods; the pill counts '
      'only this one', (tester) async {
    final semantics = tester.ensureSemantics();
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    final cash = await h.addAccount(tester, 'Cash', 1000000);
    // The day before the period starts.
    await h.logExpense(
      tester,
      'Wants',
      300000,
      accountId: cash,
      on: DateTime.utc(2026, 11, 2),
    );
    await launch(tester);
    expectAmounts(tester, ['₱7,000.00', '₱14,000.00', '₱0.00']);
    expect(find.byType(BalancePill), findsNothing);

    await h.logExpense(
      tester,
      'Wants',
      80000,
      accountId: cash,
      on: DateTime.utc(2026, 11, 3),
    );
    expect(inCard(find.text('▼ ₱800.00 this period')), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(BalancePill)),
      isSemantics(label: 'Down ₱800.00 this period'),
    );

    // A correction changes the balance and the pill, not the expenses.
    await h.run(
      tester,
      () => h.data
          .read(accountActionsProvider)
          .edit(
            cash,
            name: 'Cash',
            iconKey: 'wallet',
            newAmount: const Money(820000),
          ),
    );
    await h.settle(tester);
    expectAmounts(tester, ['₱8,200.00', '₱14,000.00', '₱800.00']);
    expect(inCard(find.text('▲ ₱1,200.00 this period')), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(BalancePill)),
      isSemantics(label: 'Up ₱1,200.00 this period'),
    );
    semantics.dispose();
  });

  group('no accounts', () {
    testWidgets('no data at all: no card', (tester) async {
      await h.onboard(tester, income: null);
      await launch(tester);
      expect(find.byType(BalanceCard), findsNothing);
    });

    testWidgets('no data but an account: the card shows', (tester) async {
      h.useTallPhone(tester);
      await h.onboard(tester, income: null);
      await h.addAccount(tester, 'Cash', 0);
      await launch(tester);
      expectAmounts(tester, ['₱0.00', '₱0.00', '₱0.00']);
      expect(find.byType(WhereItWentCard), findsNothing);
    });

    testWidgets('asks for accounts in place of an amount, with no pill or '
        'warning', (tester) async {
      h.useTallPhone(tester);
      await h.onboard(tester, income: null);
      await h.logExpense(tester, 'Wants', 35000);
      await launch(tester);
      expect(inCard(find.text(BalanceCard.noAccounts)), findsOneWidget);
      expectAmounts(tester, ['₱0.00', '₱350.00']);
      expect(find.byType(BalancePill), findsNothing);
      expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsNothing);
    });
  });

  testWidgets('the whole card opens the accounts, and Back returns', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel(BalanceCard.openLabel)),
      isSemantics(
        label: BalanceCard.openLabel,
        isButton: true,
        hasTapAction: true,
      ),
    );

    final card = tester.getRect(find.byType(BalanceCard));
    for (final spot in [
      card.center,
      card.topLeft + const Offset(24, 24),
      card.bottomRight - const Offset(24, 24),
    ]) {
      await tester.tapAt(spot);
      await h.settle(tester);
      expect(find.byType(AccountsScreen), findsOneWidget);
      // Home stays highlighted, and there is no Add button.
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      expect(find.byTooltip('Add transaction'), findsNothing);
      await tester.binding.handlePopRoute();
      await h.settle(tester);
      expect(find.byType(BalanceCard), findsOneWidget);
    }
    semantics.dispose();
  });

  // What is behind them is checked in balance_card_contrast_test.dart.
  testWidgets('all text and icons are full-strength white, except in the '
      'pill', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    final cash = await h.addAccount(tester, 'Cash', 0);
    await h.logExpense(tester, 'Wants', 32000, accountId: cash);
    await launch(tester);

    // Icons are drawn as text, so this covers them too.
    final texts = tester.widgetList<RichText>(inCard(find.byType(RichText)));
    expect(texts.length, 10); // 7 texts, 3 icons
    for (final text in texts) {
      final label = text.text.toPlainText();
      expect(
        text.text.style!.color,
        label.startsWith('▼') ? AppColors.primary : AppColors.onPrimary,
        reason: label,
      );
    }
  });

  testWidgets('income and expenses are side by side at normal text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(360, 3000) * 3;
    addTearDown(tester.view.reset);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    final income = tester.getTopLeft(inCard(find.text('Income')));
    final expenses = tester.getTopLeft(inCard(find.text('Expenses')));
    expect(income.dy, expenses.dy);
    expect(income.dx, lessThan(expenses.dx));

    final divider = tester.getRect(
      inCard(
        find.byWidgetPredicate(
          (w) =>
              w is ColoredBox && w.color == AppPalette.light.dividerOnPrimary,
        ),
      ),
    );
    expect(divider.width, 1);
    expect(divider.height, greaterThan(40));
    expect(divider.center.dx, closeTo(180, 1));
  });

  for (final width in [320.0, 360.0]) {
    testWidgets('six figures at 2x text on a $width dp phone: nothing cut '
        'off', (tester) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = Size(width, 3000) * 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      void expectWhole() {
        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byType(BalanceCard));
        final texts = inCard(find.byType(RichText));
        expect(texts, findsWidgets);
        for (final element in texts.evaluate()) {
          final text = element.renderObject! as RenderParagraph;
          final label = text.text.toPlainText();
          expect(text.didExceedMaxLines, isFalse, reason: '$label is cut off');
          final right = text.localToGlobal(Offset(text.size.width, 0)).dx;
          expect(right, lessThanOrEqualTo(card.right), reason: label);
        }
        // Stacked, because both do not fit in half the card.
        expect(
          tester.getTopLeft(inCard(find.text('Expenses'))).dy,
          greaterThan(tester.getBottomLeft(inCard(find.text('Income'))).dy),
        );
      }

      await h.onboard(tester, income: _sixFigures);
      await launch(tester);
      // "Add your accounts" has to fit too.
      expectWhole();

      final cash = await h.addAccount(tester, 'Cash', 9876543);
      await h.settle(tester);
      await h.logExpense(tester, 'Wants', 99999999, accountId: cash);
      expectAmounts(tester, ['-₱901,234.56', '₱987,654.32', '₱999,999.99']);
      expectWhole();
    });
  }
}
