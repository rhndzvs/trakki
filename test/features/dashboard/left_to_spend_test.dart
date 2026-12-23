import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/left_to_spend_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/range_chips.dart';
import 'package:trakki/shared/widgets/cards/kpi_card.dart';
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

/// The Left to spend card on Home (PRD 6.12), in the whole app.
void main() {
  late BudgetHarness h;

  // Whether amounts fit at 2x depends on the real font.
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

  Finder inCard(Finder f) =>
      find.descendant(of: find.byType(LeftToSpendCard), matching: f);

  void expectNoAmounts() {
    expect(inCard(find.textContaining('₱')), findsNothing);
  }

  testWidgets('shows the total and each spending category', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);

    expect(
      inCard(find.text('This period only: Nov 3 - Dec 2, 2026')),
      findsOneWidget,
    );
    expect(inCard(find.text(LeftToSpendCard.scopeNote)), findsOneWidget);
    expect(inCard(find.text('₱7,000.00')), findsOneWidget);
    expect(inCard(find.text('₱2,800.00')), findsOneWidget);
    expect(inCard(find.text('₱4,200.00')), findsOneWidget);
    expect(inCard(find.text('Commute')), findsNothing);
    expect(inCard(find.text('Savings')), findsNothing);

    // A new expense updates it in place.
    await spend(tester, 'Wants', 35000);
    expect(inCard(find.text('₱6,650.00')), findsOneWidget);
    expect(inCard(find.text('₱2,450.00')), findsOneWidget);

    // Budget shows the same amount left.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Budget'),
      ),
    );
    await h.settle(tester);
    expect(BudgetHarness.tileText('Wants', '₱2,450.00'), findsOneWidget);
  });

  testWidgets('sits between getting started and the range chips, and is the '
      'only big number', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);

    double top(Type t) => tester.getTopLeft(find.byType(t)).dy;
    expect(top(GettingStartedCard), lessThan(top(LeftToSpendCard)));
    expect(top(LeftToSpendCard), lessThan(top(RangeChips)));

    final big = tester
        .widgetList<MoneyText>(find.byType(MoneyText))
        .where((m) => m.style == AppTextStyles.display);
    expect(big.single.money, const Money(700000));
    // Total income: same number size as the rest, full width.
    final income = find.ancestor(
      of: find.text('Total income'),
      matching: find.byType(KpiCard),
    );
    expect(
      tester.getSize(income).width,
      tester.getSize(find.byType(LeftToSpendCard)).width,
    );
  });

  testWidgets('the range chips do not change it', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: _salary);
    await spend(tester, 'Wants', 10000, on: DateTime.utc(2026, 10, 10));
    await launch(tester);
    expect(inCard(find.text('₱7,000.00')), findsOneWidget);

    await h.tapText(tester, 'All time');
    expect(find.text('₱28,000.00'), findsWidgets); // two months of income
    expect(inCard(find.text('₱7,000.00')), findsOneWidget);
    expect(
      inCard(find.text('This period only: Nov 3 - Dec 2, 2026')),
      findsOneWidget,
    );
  });

  testWidgets('over: icon and "Over by", never a minus', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await spend(tester, 'Wants', 312000);
    await launch(tester);

    // One category over: its row says so, and the total is lower.
    expect(inCard(find.text('₱3,880.00')), findsOneWidget);
    expect(inCard(find.text('Over by ₱320.00')), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsOneWidget);

    // Then the whole plan is over: 7,000 - 3,120 - 5,000.
    await spend(tester, 'Family Support', 500000);
    expect(inCard(find.text('Over by ₱1,120.00')), findsOneWidget);
    expect(inCard(find.byIcon(AppIcons.warningOctagon)), findsNWidgets(3));
    expect(inCard(find.textContaining('-₱')), findsNothing);
  });

  testWidgets('an archived category with history shows as Archived', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await spend(tester, 'Wants', 35000);
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(wants),
    );
    await launch(tester);
    expect(inCard(find.text('Archived')), findsOneWidget);
    expect(inCard(find.text('₱6,650.00')), findsOneWidget);
  });

  group('a message instead of a figure', () {
    testWidgets('no data at all: no card', (tester) async {
      await h.onboard(tester, income: null);
      await launch(tester);
      expect(find.byType(LeftToSpendCard), findsNothing);
    });

    testWidgets('no spending categories', (tester) async {
      h.useTallPhone(tester);
      await h.onboard(
        tester,
        template: StarterTemplates.blank,
        income: _salary,
      );
      await launch(tester);
      expect(inCard(find.text(LeftToSpendCard.noCategories)), findsOneWidget);
      expectNoAmounts();
    });

    testWidgets('no income this period', (tester) async {
      h.useTallPhone(tester);
      await h.onboard(tester);
      await spend(tester, 'Wants', 35000);
      await launch(tester);
      expect(inCard(find.text(LeftToSpendCard.noIncome)), findsOneWidget);
      expectNoAmounts();
    });

    testWidgets('nothing planned', (tester) async {
      h.useTallPhone(tester);
      await h.onboard(tester, income: _salary);
      await h.run(tester, () => h.db.delete(h.db.allocationsTable).go());
      await launch(tester);
      expect(inCard(find.text(LeftToSpendCard.nothingPlanned)), findsOneWidget);
      expectNoAmounts();

      // Spent without a plan: over, and the other category is not set.
      await spend(tester, 'Wants', 50000);
      expect(inCard(find.text('Over by ₱500.00')), findsNWidgets(2));
      expect(inCard(find.text('Not set')), findsOneWidget);
    });
  });

  for (final width in [320.0, 360.0]) {
    testWidgets('fits at 2x text on a $width dp phone, nothing cut off', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = Size(width, 3000) * 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      void expectWhole() {
        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byType(LeftToSpendCard));
        final texts = inCard(find.byType(RichText));
        expect(texts, findsWidgets);
        for (final element in texts.evaluate()) {
          final text = element.renderObject;
          if (text is! RenderParagraph) {
            continue;
          }
          final label = text.text.toPlainText();
          expect(text.didExceedMaxLines, isFalse, reason: '$label is cut off');
          final right = text.localToGlobal(Offset(text.size.width, 0)).dx;
          expect(right, lessThanOrEqualTo(card.right), reason: label);
        }
      }

      await h.onboard(tester, income: _salary);
      await launch(tester);
      expectWhole();

      await spend(tester, 'Wants', 1234500);
      expect(inCard(find.textContaining('Over by')), findsNWidgets(2));
      expectWhole();
    });
  }

  testWidgets('each row is one announcement', (tester) async {
    final semantics = tester.ensureSemantics();
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await spend(tester, 'Wants', 312000);
    await launch(tester);
    expect(
      tester.getSemantics(inCard(find.text('Wants'))),
      isSemantics(label: 'Wants\nOver by ₱320.00'),
    );
    semantics.dispose();
  });
}
