import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/category_actions.dart';
import 'package:trakki/features/dashboard/presentation/screens/overview_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/range_chips.dart';
import 'package:trakki/features/dashboard/presentation/widgets/where_it_went_card.dart';
import 'package:trakki/shared/widgets/cards/chart_card.dart';
import 'package:trakki/shared/widgets/cards/kpi_card.dart';

import 'dashboard_harness.dart';

/// Home: Balance and "Where it went", always for today's period.
void main() {
  late DashboardHarness h;

  setUp(() => h = DashboardHarness());

  const went = DashboardHarness.went;
  const balance = DashboardHarness.balance;

  testWidgets('the Intern reference case matches the Budget tab', (
    tester,
  ) async {
    await h.internReference(tester);
    await h.launch(tester);

    expect(find.byType(OverviewScreen), findsOneWidget);
    // Nothing is received yet, only planned.
    expect(balance(tester), (income: '₱0.00', expenses: '₱1,760.00'));
    expect(went(tester, 'Commute'), '₱1,760.00');
    expect(went(tester, 'Savings'), '₱0.00');
    expect(went(tester, 'Wants'), '₱0.00');
    expect(went(tester, 'Family Support'), '₱0.00');

    // The analysis is on Insights. "Where it went" is the only chart card.
    expect(find.byType(RangeChips), findsNothing);
    expect(find.byType(KpiCard), findsNothing);
    expect(find.byType(ChartCard), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(WhereItWentCard)).dy,
      greaterThan(tester.getBottomLeft(find.byType(BalanceCard)).dy),
    );

    // The Budget tab shows the planned income and the same commute cost.
    await h.goTo(tester, 'Budget');
    expect(find.text('₱14,000.00'), findsWidgets);
    expect(find.text('₱1,760.00'), findsWidgets);
  });

  testWidgets('a new transaction updates the cards in place', (tester) async {
    await h.internReference(tester);
    await h.launch(tester);
    expect(went(tester, 'Wants'), '₱0.00');

    await h.addExpense(tester, 'Wants', 50000, DateTime.utc(2026, 11, 10));
    expect(went(tester, 'Wants'), '₱500.00');
    expect(balance(tester).expenses, '₱2,260.00');
  });

  testWidgets('the range on Insights never changes Home', (tester) async {
    await h.internReference(tester);
    await h.addExpense(tester, 'Wants', 50000, DateTime.utc(2026, 11, 10));
    await h.addExpense(tester, 'Wants', 20000, DateTime.utc(2026, 10, 10));
    await h.launch(tester);

    void expectNovember() {
      expect(went(tester, 'Wants'), '₱500.00');
      expect(balance(tester), (income: '₱0.00', expenses: '₱2,260.00'));
      expect(find.text('Wants · Nov 10, 2026'), findsOneWidget);
      expect(find.text('Wants · Oct 10, 2026'), findsNothing);
    }

    expectNovember();
    await h.goTo(tester, 'Insights');
    await h.tapText(tester, 'All time');
    expect(DashboardHarness.kpi(tester, 'Spent'), '₱2,460.00');
    await h.goTo(tester, 'Home');
    expectNovember();
  });

  testWidgets('an archived category shows only with data this period', (
    tester,
  ) async {
    await h.internReference(tester);
    final gifts = await h.run(
      tester,
      () => h.data
          .read(categoryActionsProvider)
          .add(
            const CategoryDraft(
              name: 'Gifts',
              kind: CategoryKind.spending,
              iconKey: 'gift',
              colorKey: 'gold',
            ),
          ),
    );
    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(gifts.id),
    );
    await h.addExpense(tester, 'Wants', 30000, DateTime.utc(2026, 11, 9));
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(wants),
    );
    await h.launch(tester);

    expect(went(tester, 'Wants'), '₱300.00');
    expect(
      find.descendant(
        of: find.widgetWithText(WhereItWentRow, 'Wants'),
        matching: find.text('Archived'),
      ),
      findsOneWidget,
    );
    expect(find.text('Gifts'), findsNothing);
  });

  testWidgets('an empty database shows only the getting-started card', (
    tester,
  ) async {
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    await h.launch(tester);
    expect(find.byType(GettingStartedCard), findsOneWidget);
    expect(find.byType(BalanceCard), findsNothing);
    expect(find.byType(WhereItWentCard), findsNothing);
  });

  testWidgets('no categories: no "Where it went"', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: allowance);
    await h.launch(tester);

    expect(balance(tester).income, '₱0.00');
    expect(find.byType(WhereItWentCard), findsNothing);
  });

  testWidgets('nothing overflows at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await h.internReference(tester);
    await h.launch(tester);
    expect(find.byType(WhereItWentCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
