import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/templates/starter_template.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/budget/presentation/screens/budget_screen.dart';
import 'package:trakki/features/budget/presentation/widgets/summary_card.dart';
import 'package:trakki/features/settings/presentation/screens/categories_screen.dart';
import 'package:trakki/features/settings/presentation/screens/income_sources_screen.dart';
import 'package:trakki/features/shell/presentation/app_tab.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/feedback/empty_state.dart';

import '../../support/app_test_cleanup.dart';
import '../../support/intern_template.dart';
import 'budget_test_harness.dart';

const _noIncomeNow = 'No income for this period yet';
const _noIncomePast = 'No income in this period';
const _noCategories = 'No categories yet';
const _addIncome = 'Add income';
const _addCategory = 'Add category';

/// The empty states of the two tabs that show a period, in the whole app.
void main() {
  late BudgetHarness h;

  // Whether text and both cards fit depends on the real font.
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

  /// A phone with a 24 dp status bar and a 24 dp gesture area.
  void usePhone(WidgetTester tester, {double width = 360, double scale = 1}) {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = Size(width, 780) * 3;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 72);
    tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: 72);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> goTo(WidgetTester tester, AppTab tab) async {
    await tester.tap(find.byType(NavigationDestination).at(tab.index));
    await h.settle(tester);
  }

  Future<void> launch(
    WidgetTester tester, {
    AppTab tab = AppTab.budget,
    StarterTemplate template = StarterTemplates.blank,
    IncomeDraft? income,
    DateTime? oneOffOn,
  }) async {
    await h.onboard(tester, template: template, income: income);
    if (oneOffOn != null) {
      await h.run(
        tester,
        () => h.data
            .read(transactionRepositoryProvider)
            .add(
              type: TransactionType.income,
              amount: const Money(50000),
              occurredOn: oneOffOn,
            ),
      );
    }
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
    await goTo(tester, tab);
  }

  Future<void> previousPeriod(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
  }

  AppTab currentTab(WidgetTester tester) =>
      AppTab.values[tester
          .widget<NavigationBar>(find.byType(NavigationBar))
          .selectedIndex];

  Finder button(String label) => find.widgetWithText(AppButton, label);

  group('Budget', () {
    for (final (label, screen) in [
      (_addIncome, IncomeSourcesScreen),
      (_addCategory, CategoriesScreen),
    ]) {
      testWidgets('"$label" opens $screen; both Backs return to Budget', (
        tester,
      ) async {
        usePhone(tester);
        await launch(tester);

        for (final systemBack in [false, true]) {
          await tester.tap(button(label));
          await h.settle(tester);
          expect(find.byType(screen), findsOneWidget);
          // Settings and its screens belong to Home.
          expect(currentTab(tester), AppTab.overview);
          expect(find.byTooltip('Add transaction'), findsNothing);

          if (systemBack) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(find.byTooltip('Back'));
          }
          await h.settle(tester);
          expect(find.byType(screen), findsNothing);
          expect(find.byType(BudgetScreen), findsOneWidget);
          expect(currentTab(tester), AppTab.budget);
          expect(find.byTooltip('Add transaction'), findsOneWidget);
        }
      });
    }

    testWidgets('both states and their buttons fit on a normal phone', (
      tester,
    ) async {
      usePhone(tester);
      await launch(tester);

      expect(find.text(_noIncomeNow), findsOneWidget);
      expect(find.text(_noCategories), findsOneWidget);
      expect(find.byType(SummaryCard), findsNothing);
      // Without scrolling, everything ends above the Add button.
      final addTop = tester.getRect(find.byType(FloatingActionButton)).top;
      for (final state in find.byType(EmptyState).evaluate()) {
        final rect = tester.getRect(find.byWidget(state.widget));
        expect(rect.bottom, lessThanOrEqualTo(addTop));
      }
      for (final label in [_addIncome, _addCategory]) {
        expect(
          tester.getSize(button(label)).height,
          greaterThanOrEqualTo(AppSpacing.minTouchTarget),
        );
      }
    });

    for (final width in [320.0, 360.0]) {
      testWidgets('nothing is cut off at 2x text on a $width dp phone', (
        tester,
      ) async {
        usePhone(tester, width: width, scale: 2);
        await launch(tester);

        for (final text in [
          _noIncomeNow,
          _addIncome,
          _noCategories,
          _addCategory,
        ]) {
          await tester.scrollUntilVisible(
            find.text(text),
            100,
            scrollable: find
                .descendant(
                  of: find.byType(BudgetScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pump();
          expect(
            tester
                .renderObject<RenderParagraph>(find.text(text))
                .didExceedMaxLines,
            isFalse,
            reason: '$text is cut off',
          );
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a past period has no income button and keeps its period', (
      tester,
    ) async {
      usePhone(tester);
      await launch(tester);
      await previousPeriod(tester);

      expect(find.text(_noIncomePast), findsOneWidget);
      expect(
        find.text('Tap + and add income dated in this period.'),
        findsOneWidget,
      );
      expect(find.text(_noIncomeNow), findsNothing);
      expect(button(_addIncome), findsNothing);
      expect(find.byType(SummaryCard), findsNothing);

      // Categories are shared by every period, so that button stays.
      await tester.tap(button(_addCategory));
      await h.settle(tester);
      expect(find.byType(CategoriesScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await h.settle(tester);
      expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);
    });

    testWidgets('one-off income only: its line and the summary, no "no '
        'income"', (tester) async {
      usePhone(tester);
      await launch(tester, oneOffOn: DateTime.utc(2026, 10, 10));
      expect(find.text(_noIncomeNow), findsOneWidget);

      await previousPeriod(tester);
      expect(find.text('One-off income'), findsOneWidget);
      expect(find.text(_noIncomePast), findsNothing);
      expect(find.byType(SummaryCard), findsOneWidget);
    });

    testWidgets('a source with no workdays yet shows the summary', (
      tester,
    ) async {
      usePhone(tester);
      await launch(tester, income: internship);
      expect(find.byType(SummaryCard), findsOneWidget);
      expect(find.text(_noIncomeNow), findsNothing);
    });

    testWidgets('a percent-only plan with no income has no summary', (
      tester,
    ) async {
      usePhone(tester);
      await launch(tester, template: StarterTemplates.fiftyThirtyTwenty);
      expect(find.byType(SummaryCard), findsNothing);
      expect(find.text('Needs'), findsOneWidget);
      expect(find.text(_noCategories), findsNothing);
    });

    testWidgets('a fixed plan with no income keeps its warning', (
      tester,
    ) async {
      usePhone(tester);
      await launch(tester, template: internTemplate);
      expect(find.byType(SummaryCard), findsOneWidget);
      expect(find.textContaining('₱1,760.00 over your income'), findsOneWidget);
    });
  });

  group('Activity', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('one title and one line, now and in the past, at ${scale}x', (
        tester,
      ) async {
        usePhone(tester, scale: scale);
        await launch(tester, tab: AppTab.activity);
        expect(find.text('Nothing logged yet'), findsOneWidget);
        expect(find.text('Tap + to add an expense or income.'), findsOneWidget);
        expect(find.textContaining('No expenses yet'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(EmptyState),
            matching: find.byType(AppButton),
          ),
          findsNothing,
        );

        await previousPeriod(tester);
        expect(find.text('Nothing logged in this period'), findsOneWidget);
        expect(
          find.text('Tap + and pick a date in this period.'),
          findsOneWidget,
        );
        expect(find.textContaining('first one'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
