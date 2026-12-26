import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/features/dashboard/presentation/screens/insights_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/custom_range_sheet.dart';
import 'package:trakki/features/dashboard/presentation/widgets/insights_charts.dart';
import 'package:trakki/features/dashboard/presentation/widgets/range_chips.dart';
import 'package:trakki/features/dashboard/presentation/widgets/week_card.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/cards/chart_card.dart';
import 'package:trakki/shared/widgets/cards/kpi_card.dart';

import 'dashboard_harness.dart';

/// Insights: this week, then figures and charts for a range, in the whole
/// app.
void main() {
  late DashboardHarness h;

  setUp(() => h = DashboardHarness());

  const kpi = DashboardHarness.kpi;

  String weekTotal(WidgetTester tester) =>
      DashboardHarness.amountIn(tester, find.byType(WeekCard));

  /// The spoken summary of the week's bars.
  Finder weekDay(String text) => find.bySemanticsLabel(
    RegExp('^Spending by day: .*${RegExp.escape(text)}'),
  );

  Future<void> launch(WidgetTester tester, {DateTime Function()? clock}) async {
    if (clock == null) {
      await h.launch(tester);
    } else {
      await h.launch(tester, clock: clock);
    }
    await h.goTo(tester, 'Insights');
    expect(find.byType(InsightsScreen), findsOneWidget);
  }

  testWidgets('week, chips, caption, figures, then the charts, with no Add '
      'button', (tester) async {
    await h.internReference(tester);
    await h.launch(tester);
    expect(find.byTooltip('Add transaction'), findsOneWidget);
    await h.goTo(tester, 'Insights');

    expect(find.byTooltip('Add transaction'), findsNothing);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
    final tops = [
      find.byType(WeekCard),
      find.byType(RangeChips),
      find.text('Nov 3, 2026 - Dec 2, 2026 · 1 period'),
      find.widgetWithText(KpiCard, 'Spent'),
      find.text('Planned income per period'),
      find.text('Spending by category'),
      find.text('Savings progress'),
      find.text('Budget versus actual'),
    ].map((f) => tester.getTopLeft(f).dy).toList();
    expect(tops, [...tops]..sort());
    expect(find.byType(ChartCard), findsNWidgets(4));

    expect(kpi(tester, 'Spent'), '₱1,760.00');
    expect(kpi(tester, 'Saved'), '₱0.00');
    expect(kpi(tester, 'Planned income'), '₱14,000.00');

    // Side by side, the same height.
    final spent = tester.getRect(find.widgetWithText(KpiCard, 'Spent'));
    final saved = tester.getRect(find.widgetWithText(KpiCard, 'Saved'));
    expect(spent.right, lessThan(saved.left));
    expect(spent.top, saved.top);
    expect(spent.size, saved.size);

    await h.tapText(tester, 'All time');
    expect(kpi(tester, 'Planned income'), '₱14,000.00');
    expect(kpi(tester, 'Spent'), '₱1,760.00');
  });

  testWidgets('this week counts dated spending only, and no range changes it', (
    tester,
  ) async {
    await h.internReference(tester); // ₱1,760 commute on Nov 3
    await h.addExpense(tester, 'Wants', 10000, DateTime.utc(2026, 11, 14));
    await h.addExpense(tester, 'Wants', 25000, DateTime.utc(2026, 11, 16));
    await h.addExpense(tester, 'Savings', 90000, DateTime.utc(2026, 11, 17));
    await launch(tester);

    expect(find.text('Nov 15 - 21'), findsOneWidget);
    expect(weekTotal(tester), '₱250.00');
    await h.tapText(tester, 'All time');
    expect(weekTotal(tester), '₱250.00');

    // A commute counts on its day, like any expense.
    await h.addExpense(tester, 'Commute', 22000, DateTime.utc(2026, 11, 20));
    expect(weekTotal(tester), '₱470.00');
  });

  testWidgets('a new transaction updates the figures in place', (tester) async {
    await h.internReference(tester);
    await launch(tester);

    await h.addExpense(tester, 'Wants', 50000, DateTime.utc(2026, 11, 10));
    expect(kpi(tester, 'Spent'), '₱2,260.00');

    // A deposit is saved, never spent.
    await h.addExpense(tester, 'Savings', 100000, DateTime.utc(2026, 11, 11));
    expect(kpi(tester, 'Saved'), '₱1,000.00');
    expect(kpi(tester, 'Spent'), '₱2,260.00');
  });

  testWidgets('presets change the figures and the caption', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    // ₱10,000 a month from October: data in two periods only.
    await h.addIncome(tester, startsInPeriod: '2026-10', income: allowance);
    await launch(tester);
    expect(find.text('Nov 3, 2026 - Dec 2, 2026 · 1 period'), findsOneWidget);

    final twoPeriods = find.text('Oct 3, 2026 - Dec 2, 2026 · 2 periods');
    for (final range in ['Last 3', 'Last 6', 'All time']) {
      await h.tapText(tester, range);
      expect(kpi(tester, 'Planned income'), '₱20,000.00', reason: range);
      expect(twoPeriods, findsOneWidget, reason: range);
    }

    // The choice survives a tab switch.
    await h.goTo(tester, 'Budget');
    await h.goTo(tester, 'Insights');
    expect(twoPeriods, findsOneWidget);

    await h.tapText(tester, 'This period');
    expect(kpi(tester, 'Planned income'), '₱10,000.00');
  });

  testWidgets('the custom range sheet validates and applies', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: allowance);
    await launch(tester);

    await h.tapText(tester, 'Custom');
    final save = find.widgetWithText(AppButton, 'Save');
    bool saveEnabled() => tester.widget<AppButton>(save).onPressed != null;
    expect(saveEnabled(), isTrue); // Nov to Nov

    // To one back (October), From still November: From is after To.
    await tester.tap(find.byTooltip('Previous period').last);
    await h.settle(tester);
    expect(find.text(CustomRangeSheet.fromAfterToMessage), findsOneWidget);
    expect(saveEnabled(), isFalse);

    // From two back (September): valid again.
    await tester.tap(find.byTooltip('Previous period').first);
    await h.settle(tester);
    await tester.tap(find.byTooltip('Previous period').first);
    await h.settle(tester);
    expect(find.text(CustomRangeSheet.fromAfterToMessage), findsNothing);
    expect(saveEnabled(), isTrue);
    await tester.tap(save);
    await h.settle(tester);

    // September had no data, so the range starts at October.
    expect(find.text('Oct 3, 2026 - Nov 2, 2026 · 1 period'), findsOneWidget);
    expect(kpi(tester, 'Planned income'), '₱10,000.00');
  });

  testWidgets('no data at all: an empty state that says what to do', (
    tester,
  ) async {
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    await launch(tester);
    expect(find.text(InsightsScreen.emptyTitle), findsOneWidget);
    expect(find.text(InsightsScreen.emptyMessage), findsOneWidget);
    expect(find.byType(WeekCard), findsNothing);
    expect(find.byType(RangeChips), findsNothing);
    expect(find.byType(KpiCard), findsNothing);
  });

  testWidgets('loading and error states', (tester) async {
    await h.onboard(tester);
    await h.launch(tester, view: const AsyncLoading());
    await h.goTo(tester, 'Insights');
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    await h.close(tester);

    await h.launch(tester, view: AsyncError(StateError('x'), StackTrace.empty));
    await h.goTo(tester, 'Insights');
    expect(
      find.textContaining("We couldn't load this screen."),
      findsOneWidget,
    );
    expect(find.widgetWithText(AppButton, 'Try again'), findsOneWidget);
  });

  testWidgets('no categories: the charts show their empty states', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: allowance);
    await launch(tester);

    expect(find.text(InsightsCharts.noSpending), findsOneWidget);
    expect(find.text(InsightsCharts.noSavings), findsOneWidget);
    expect(find.text(InsightsCharts.noCategories), findsOneWidget);
    expect(
      find.bySemanticsLabel('Planned income per period: Nov ₱10,000.00'),
      findsOneWidget,
    );
  });

  testWidgets('every chart has a screen reader summary', (tester) async {
    await h.internReference(tester);
    await h.addExpense(tester, 'Wants', 50000, DateTime.utc(2026, 11, 10));
    await h.addExpense(tester, 'Wants', 20000, DateTime.utc(2026, 10, 10));
    await launch(tester);

    expect(
      find.bySemanticsLabel('Planned income per period: Nov ₱14,000.00'),
      findsOneWidget,
    );
    // Also for a single period.
    expect(
      find.bySemanticsLabel(
        'Spending by category: Nov: Commute ₱1,760.00, Wants ₱500.00',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Savings progress: Nov saved ₱0.00 of ₱5,240.00 target',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Budget versus actual: Commute budget ')),
      findsOneWidget,
    );

    await h.tapText(tester, 'All time');
    expect(
      find.bySemanticsLabel(
        'Spending by category: Oct: Wants ₱200.00; '
        'Nov: Commute ₱1,760.00, Wants ₱500.00',
      ),
      findsOneWidget,
    );
  });

  testWidgets('left open overnight, it moves to the new day, week, and period '
      'on return', (tester) async {
    await h.internReference(tester);
    await h.addExpense(tester, 'Wants', 25000, DateTime.utc(2026, 11, 28));
    // Saturday, then Sunday: a new week in the same period.
    var now = DateTime.utc(2026, 11, 28, 12);
    await launch(tester, clock: () => now);
    expect(find.text('Nov 22 - 28'), findsOneWidget);
    expect(weekTotal(tester), '₱250.00');

    // The states a phone goes through, in order.
    Future<void> comeBackAt(DateTime time) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      now = time;
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await h.settle(tester);
    }

    await comeBackAt(DateTime.utc(2026, 11, 29, 12));
    expect(find.text('Nov 29 - Dec 5'), findsOneWidget);
    expect(weekTotal(tester), '₱0.00');
    expect(weekDay('Sun Nov 29, 2026 ₱0.00'), findsOneWidget);
    expect(find.text('Nov 3, 2026 - Dec 2, 2026 · 1 period'), findsOneWidget);

    // Dec 3 begins the next period: Home and Budget follow too.
    await comeBackAt(DateTime.utc(2026, 12, 3, 12));
    await h.goTo(tester, 'Home');
    expect(find.text('Thursday, December 3'), findsOneWidget);
    // No workdays yet, so nothing to compare.
    expect(DashboardHarness.balance(tester), (
      income: '₱0.00',
      expenses: '₱0.00',
    ));
    expect(find.byType(BalancePill), findsNothing);
    await h.goTo(tester, 'Budget');
    expect(find.text('Dec 3 - Jan 2, 2027'), findsOneWidget);
  });

  testWidgets('nothing overflows at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await h.internReference(tester);
    await launch(tester);
    expect(find.byType(KpiCard), findsWidgets);
    expect(tester.takeException(), isNull);
    await h.tapText(tester, 'All time');
    expect(tester.takeException(), isNull);
  });
}
