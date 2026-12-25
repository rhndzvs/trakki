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
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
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

  Future<void> spend(
    WidgetTester tester,
    String categoryName,
    int minor, {
    DateTime? on,
  }) async {
    final id = await h.categoryId(tester, categoryName);
    await h.run(
      tester,
      () => h.data
          .read(transactionRepositoryProvider)
          .add(
            type: TransactionType.expense,
            amount: Money(minor),
            occurredOn: on ?? DateTime.utc(2026, 11, 10),
            categoryId: id,
          ),
    );
    await h.settle(tester);
  }

  Future<void> setOnsiteDays(WidgetTester tester, int days) async {
    final commute = await h.categoryId(tester, 'Commute');
    await h.run(
      tester,
      () => h.data
          .read(allocationRepositoryProvider)
          .setUnits('2026-11', commute, days),
    );
    await h.settle(tester);
  }

  Finder inCard(Finder f) =>
      find.descendant(of: find.byType(BalanceCard), matching: f);

  /// The card's amounts in order: balance, income, expenses.
  void expectAmounts(WidgetTester tester, List<String> amounts) {
    final shown = tester
        .widgetList<MoneyText>(inCard(find.byType(MoneyText)))
        .map((m) => m.formatter.format(m.money));
    expect(shown, amounts);
  }

  testWidgets('shows balance, income, and expenses, and updates in place', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await setOnsiteDays(tester, 8);
    await launch(tester);

    expect(inCard(find.text('Balance')), findsOneWidget);
    expect(inCard(find.text('Nov 3 - Dec 2, 2026')), findsNothing);
    expect(inCard(find.text('Income')), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.trendUp)), findsOneWidget);
    expect(inCard(find.text('Expenses')), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.trendDown)), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsNothing);
    // October has no data.
    expect(find.byType(BalancePill), findsNothing);
    // PRD 6.5, commute included.
    expectAmounts(tester, ['₱12,240.00', '₱14,000.00', '₱1,760.00']);

    await spend(tester, 'Wants', 35000);
    expectAmounts(tester, ['₱11,890.00', '₱14,000.00', '₱2,110.00']);

    // Money saved stays in the balance.
    await spend(tester, 'Savings', 100000);
    expectAmounts(tester, ['₱11,890.00', '₱14,000.00', '₱2,110.00']);
  });

  testWidgets('sits between getting started and "Where it went", and is the '
      'only big number', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);

    double top(Type t) => tester.getTopLeft(find.byType(t)).dy;
    expect(top(GettingStartedCard), lessThan(top(BalanceCard)));
    expect(top(BalanceCard), lessThan(top(WhereItWentCard)));

    final big = tester
        .widgetList<MoneyText>(find.byType(MoneyText))
        .where((m) => m.style == AppTextStyles.display);
    expect(big.single.money, const Money(1400000));
  });

  testWidgets('below zero: a minus and an icon', (tester) async {
    final semantics = tester.ensureSemantics();
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await spend(tester, 'Wants', 1432000);
    await launch(tester);

    expectAmounts(tester, ['-₱320.00', '₱14,000.00', '₱14,320.00']);
    expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsOneWidget);
    expect(inCard(find.text('Over by ₱320.00')), findsOneWidget);
    expect(
      tester.getSemantics(inCard(find.text('-₱320.00'))),
      isSemantics(label: '${BalanceCard.belowZeroLabel}\n-₱320.00'),
    );
    expect(
      tester.getSemantics(inCard(find.text('Expenses'))),
      isSemantics(label: 'Expenses\n₱14,320.00'),
    );
    semantics.dispose();
  });

  testWidgets('the pill compares with the same day of the period before', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: _salary);
    // Today is day 18, and so was Oct 20. Oct 21 is too late to count.
    await spend(tester, 'Wants', 120000, on: DateTime.utc(2026, 10, 20));
    await spend(tester, 'Wants', 500000, on: DateTime.utc(2026, 10, 21));
    await launch(tester);
    expect(inCard(find.text('▲ ₱1,200.00 vs last period')), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(BalancePill)),
      isSemantics(label: 'Up ₱1,200.00 vs last period'),
    );

    await spend(tester, 'Wants', 200000);
    expect(inCard(find.text('▼ ₱800.00 vs last period')), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(BalancePill)),
      isSemantics(label: 'Down ₱800.00 vs last period'),
    );
    semantics.dispose();
  });

  testWidgets('no change in the pill while workdays are missing, but "Over '
      'by" still shows', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    // Paid per day since October.
    await h.addIncome(tester, startsInPeriod: '2026-10');
    final source = await h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get()).single,
    );
    Future<void> setWorkdays(String periodKey, int days) async {
      await h.run(
        tester,
        () => h.data
            .read(periodIncomeRepositoryProvider)
            .setUnits(periodKey, source.id, days),
      );
      await h.settle(tester);
    }

    await setWorkdays('2026-10', 20);
    await launch(tester);
    expectAmounts(tester, ['₱0.00', '₱0.00', '₱0.00']);
    expect(find.byType(BalancePill), findsNothing);

    await spend(tester, 'Wants', 32000);
    expect(inCard(find.text('Over by ₱320.00')), findsOneWidget);

    await setWorkdays('2026-11', 18);
    // 18 × ₱700 less ₱320, against 20 × ₱700.
    expect(inCard(find.text('▼ ₱1,720.00 vs last period')), findsOneWidget);
  });

  testWidgets('the pill names the month when periods start on day 1', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: _salary);
    await h.run(
      tester,
      () => h.data.read(settingsRepositoryProvider).update(periodStartDay: 1),
    );
    await spend(tester, 'Wants', 120000, on: DateTime.utc(2026, 10, 20));
    await launch(tester);
    expect(inCard(find.text('▲ ₱1,200.00 vs October')), findsOneWidget);
  });

  group('no income', () {
    testWidgets('no data at all: no card', (tester) async {
      await h.onboard(tester, income: null);
      await launch(tester);
      expect(find.byType(BalanceCard), findsNothing);
    });

    testWidgets('nothing in this period: zeros, no warning', (tester) async {
      h.useTallPhone(tester);
      await h.onboard(tester);
      await spend(tester, 'Wants', 10000, on: DateTime.utc(2026, 10, 10));
      // Onsite days alone do not count on Home (PRD 6.8).
      await setOnsiteDays(tester, 8);
      await launch(tester);
      expectAmounts(tester, ['₱0.00', '₱0.00', '₱0.00']);
      expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsNothing);
    });

    testWidgets('an expense only: below zero', (tester) async {
      h.useTallPhone(tester);
      await h.onboard(tester);
      await spend(tester, 'Wants', 35000);
      await launch(tester);
      expectAmounts(tester, ['-₱350.00', '₱0.00', '₱350.00']);
      expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsOneWidget);
    });
  });

  // What is behind them is checked in balance_card_contrast_test.dart.
  testWidgets('all text and icons are full-strength white, except in the '
      'pill', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await spend(tester, 'Wants', 1432000);
    await launch(tester);

    // Icons are drawn as text, so this covers them too.
    final texts = tester.widgetList<RichText>(inCard(find.byType(RichText)));
    expect(texts.length, 10); // 7 texts, 3 icons
    for (final text in texts) {
      final label = text.text.toPlainText();
      expect(
        text.text.style!.color,
        label.startsWith('Over by') ? AppColors.primary : AppColors.onPrimary,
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
          (w) => w is ColoredBox && w.color == AppPalette.light.dividerOnPrimary,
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
      expectWhole();

      await spend(tester, 'Wants', 99999999);
      await spend(tester, 'Family Support', 88888888);
      expectAmounts(tester, ['-₱901,234.55', '₱987,654.32', '₱1,888,888.87']);
      expectWhole();
    });
  }
}
