import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart'
    show FontLoader, MethodCall, SystemChannels, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_parser.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/templates/starter_template.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/budget/presentation/screens/budget_screen.dart';
import 'package:trakki/features/dashboard/presentation/screens/insights_screen.dart';
import 'package:trakki/features/dashboard/presentation/screens/overview_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:trakki/features/settings/presentation/screens/categories_screen.dart';
import 'package:trakki/features/settings/presentation/screens/income_sources_screen.dart';
import 'package:trakki/features/shell/presentation/app_tab.dart';
import 'package:trakki/features/transactions/presentation/screens/activity_screen.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/app_list_tile.dart';

import '../../domain/backup/backup_fixtures.dart';
import '../../support/app_test_cleanup.dart';
import '../../support/intern_template.dart';
import '../budget/budget_test_harness.dart';

const _income = 'Add your income';
const _plan = 'Plan your budget';
const _expense = 'Log your first expense';

/// The getting-started card on Home (PRD 6.11), in the whole app.
void main() {
  late BudgetHarness h;

  // Whether titles fit at 2x depends on the real font.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  // Today is Nov 20, 2026; with start day 3 the period is Nov 3 - Dec 2.
  setUp(() => h = BudgetHarness());

  Future<void> launch(WidgetTester tester, {DateTime? now}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(() => now ?? budgetNow),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<Transaction> log(
    WidgetTester tester,
    TransactionType type, {
    String? category,
  }) async {
    final id = category == null ? null : await h.categoryId(tester, category);
    final saved = await h.run(
      tester,
      () => h.data
          .read(transactionRepositoryProvider)
          .add(
            type: type,
            amount: const Money(5000),
            occurredOn: DateTime.utc(2026, 11, 10),
            categoryId: id,
          ),
    );
    await h.settle(tester);
    return saved;
  }

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(AppListTile));

  /// The steps shown as done. Checks that icon and text agree on each row.
  Set<String> doneSteps(WidgetTester tester) {
    final done = <String>{};
    for (final title in [_income, _plan, _expense]) {
      Finder inRow(Finder f) => find.descendant(of: row(title), matching: f);
      final isDone = inRow(find.text('Done')).evaluate().isNotEmpty;
      expect(
        inRow(find.byIcon(isDone ? AppIcons.checkCircle : AppIcons.circle)),
        findsOneWidget,
        reason: title,
      );
      expect(inRow(find.text('To do')), isDone ? findsNothing : findsOneWidget);
      if (isDone) {
        done.add(title);
      }
    }
    expect(find.text('${done.length} of 3 done'), findsOneWidget);
    return done;
  }

  AppTab currentTab(WidgetTester tester) =>
      AppTab.values[tester
          .widget<NavigationBar>(find.byType(NavigationBar))
          .selectedIndex];

  void expectHome(WidgetTester tester) {
    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(find.byType(GettingStartedCard), findsOneWidget);
    expect(currentTab(tester), AppTab.overview);
    expect(find.byTooltip('Add transaction'), findsOneWidget);
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await h.settle(tester);
  }

  // Without income: "I'll add it later" on the last setup step.
  group('steps already done after setup', () {
    final cases = <(StarterTemplate, IncomeDraft?, Set<String>)>[
      (StarterTemplates.blank, null, {}),
      (StarterTemplates.blank, internship, {_income}),
      (StarterTemplates.fiftyThirtyTwenty, null, {_plan}),
      (StarterTemplates.fiftyThirtyTwenty, internship, {_income, _plan}),
      (StarterTemplates.withFamily, null, {_plan}),
      (StarterTemplates.withFamily, internship, {_income, _plan}),
      (internTemplate, null, {_plan}),
      (internTemplate, internship, {_income, _plan}),
    ];
    for (final (template, income, done) in cases) {
      final name = '${template.name}, ${income == null ? 'no ' : ''}income';
      testWidgets(name, (tester) async {
        await h.onboard(tester, template: template, income: income);
        await launch(tester);
        expect(doneSteps(tester), done);
        // Per-day income with no workdays is no data yet: only the card.
        expect(find.byType(BalanceCard), findsNothing);
      });
    }
  });

  testWidgets('with some data the card sits above Balance', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    await log(tester, TransactionType.income);
    await launch(tester);

    expect(doneSteps(tester), {_income});
    expect(
      tester.getBottomLeft(find.byType(GettingStartedCard)).dy,
      lessThan(tester.getTopLeft(find.byType(BalanceCard)).dy),
    );
  });

  testWidgets('it goes with the first expense and returns if that is deleted', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await launch(tester);
    expect(find.byType(GettingStartedCard), findsOneWidget);

    final lunch = await log(tester, TransactionType.expense, category: 'Wants');
    expect(find.byType(GettingStartedCard), findsNothing);
    expect(find.byType(BalanceCard), findsOneWidget);

    await h.run(
      tester,
      () => h.data.read(transactionRepositoryProvider).delete(lunch.id),
    );
    await h.settle(tester);
    expect(doneSteps(tester), {_income, _plan});
  });

  testWidgets('a savings deposit finishes the last step', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await log(tester, TransactionType.expense, category: 'Savings');
    await launch(tester);
    expect(find.byType(GettingStartedCard), findsNothing);
  });

  testWidgets('a new month does not bring it back', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await log(tester, TransactionType.expense, category: 'Wants');
    await launch(tester, now: DateTime.utc(2027, 2, 20, 12));
    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(find.byType(BalanceCard), findsOneWidget);
    expect(find.byType(GettingStartedCard), findsNothing);
  });

  testWidgets('a restored backup decides the steps', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    final parsed = BackupParser.parse(
      encode(fullFile()),
      currentSchemaVersion: h.db.schemaVersion,
      today: DateTime.utc(2026, 11, 20),
    ) as BackupValid;
    await h.run(
      tester,
      () => h.data.read(restoreBackupProvider).restore(parsed.document),
    );
    await launch(tester);
    // The file has a source, a plan, and an expense.
    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(find.byType(GettingStartedCard), findsNothing);
  });

  group('opening a step, and Back', () {
    final screens = <(String, StarterTemplate, Type)>[
      (_income, StarterTemplates.blank, IncomeSourcesScreen),
      (_plan, StarterTemplates.blank, CategoriesScreen),
    ];
    for (final (step, template, screen) in screens) {
      testWidgets('"$step" opens $screen; both Backs return to Home', (
        tester,
      ) async {
        await h.onboard(tester, template: template, income: null);
        await launch(tester);

        await h.tapText(tester, step);
        expect(find.byType(screen), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await h.settle(tester);
        expect(find.byType(screen), findsNothing);
        expectHome(tester);

        await h.tapText(tester, step);
        expect(find.byType(screen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(screen), findsNothing);
        expectHome(tester);
      });

      testWidgets('$screen opened from Home belongs to Home', (tester) async {
        await h.onboard(tester, template: template, income: null);
        await launch(tester);
        await h.tapText(tester, step);
        expect(currentTab(tester), AppTab.overview);
        expect(find.byTooltip('Add transaction'), findsNothing);
      });
    }

    testWidgets('"$_plan" opens Budget when there are categories; Back '
        'returns to Home', (tester) async {
      await h.onboard(tester, template: StarterTemplates.blank, income: null);
      await h.run(
        tester,
        () => h.data
            .read(categoryRepositoryProvider)
            .add(
              name: 'Food',
              kind: CategoryKind.spending,
              iconKey: 'wallet',
              colorKey: 'pink',
            ),
      );
      await launch(tester);

      await h.tapText(tester, _plan);
      expect(find.byType(BudgetScreen), findsOneWidget);
      expect(find.byType(CategoriesScreen), findsNothing);
      await systemBack(tester);
      expect(find.byType(BudgetScreen), findsNothing);
      expectHome(tester);
    });

    testWidgets('Budget opened from Home highlights the Budget tab', (
      tester,
    ) async {
      await h.onboard(tester, income: null);
      await h.run(tester, () => h.db.delete(h.db.allocationsTable).go());
      await launch(tester);
      await h.tapText(tester, _plan);
      expect(find.byType(BudgetScreen), findsOneWidget);
      expect(currentTab(tester), AppTab.budget);
      expect(find.byTooltip('Add transaction'), findsOneWidget);
    });

    // The tabs replace whatever a step opened: Back must not dig it up.
    const mainScreens = <AppTab, Type>{
      AppTab.overview: OverviewScreen,
      AppTab.budget: BudgetScreen,
      AppTab.activity: ActivityScreen,
      AppTab.insights: InsightsScreen,
    };
    for (final (step, opened) in [
      (_income, IncomeSourcesScreen),
      (_plan, CategoriesScreen),
      (_plan, BudgetScreen),
    ]) {
      for (final MapEntry(key: tab, value: main) in mainScreens.entries) {
        testWidgets('from $opened, the ${tab.label} tab opens its main '
            'screen, and Back does not return', (tester) async {
          final exits = <MethodCall>[];
          final messenger = tester.binding.defaultBinaryMessenger;
          messenger.setMockMethodCallHandler(SystemChannels.platform, (
            call,
          ) async {
            if (call.method == 'SystemNavigator.pop') {
              exits.add(call);
            }
            return null;
          });
          addTearDown(
            () => messenger.setMockMethodCallHandler(
              SystemChannels.platform,
              null,
            ),
          );
          await h.onboard(
            tester,
            template: StarterTemplates.blank,
            income: null,
          );
          if (opened == BudgetScreen) {
            await h.run(
              tester,
              () => h.data
                  .read(categoryRepositoryProvider)
                  .add(
                    name: 'Food',
                    kind: CategoryKind.spending,
                    iconKey: 'wallet',
                    colorKey: 'pink',
                  ),
            );
          }
          await launch(tester);
          await h.tapText(tester, step);
          expect(find.byType(opened), findsOneWidget);

          await tester.tap(find.byType(NavigationDestination).at(tab.index));
          await h.settle(tester);

          // Also looks below the visible screen, where Back would find it.
          void expectOnlyMain() {
            for (final screen in {...mainScreens.values, opened}) {
              expect(
                find.byType(screen, skipOffstage: false),
                screen == main ? findsOneWidget : findsNothing,
                reason: '$screen',
              );
            }
            expect(currentTab(tester), tab);
            expect(
              find.byTooltip('Add transaction'),
              tab.showsAddButton ? findsOneWidget : findsNothing,
            );
          }

          expectOnlyMain();
          expect(exits, isEmpty);
          // As from any tab, Back now leaves the app.
          await systemBack(tester);
          expectOnlyMain();
          expect(exits, hasLength(1));
        });
      }
    }

    testWidgets('"$_expense" opens the add sheet over Home', (tester) async {
      await h.onboard(tester, income: null);
      await launch(tester);

      await h.tapText(tester, _expense);
      expect(find.text('Add expense'), findsOneWidget);
      await systemBack(tester);
      expect(find.text('Add expense'), findsNothing);
      expectHome(tester);
    });

    testWidgets('a done step does nothing', (tester) async {
      await h.onboard(tester);
      await launch(tester);
      await h.tapText(tester, _income);
      expect(find.byType(IncomeSourcesScreen), findsNothing);
      expectHome(tester);
    });
  });

  for (final width in [320.0, 360.0]) {
    testWidgets('fits at 2x text on a $width dp phone, 48 dp targets', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = Size(width, 780) * 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await h.onboard(tester, template: StarterTemplates.blank, income: null);
      await launch(tester);

      expect(tester.takeException(), isNull);
      for (final title in [_income, _plan, _expense]) {
        await tester.ensureVisible(find.text(title));
        await tester.pump();
        expect(
          tester.getSize(row(title)).height,
          greaterThanOrEqualTo(AppSpacing.minTouchTarget),
        );
        final text = tester.renderObject<RenderParagraph>(find.text(title));
        expect(text.didExceedMaxLines, isFalse, reason: '$title is cut off');
      }
    });
  }

  testWidgets('each step is one announcement with its state', (tester) async {
    final semantics = tester.ensureSemantics();
    await h.onboard(tester, income: null);
    await launch(tester);

    expect(
      tester.getSemantics(find.text(_income)),
      isSemantics(label: '$_income\nTo do', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text(_plan)),
      isSemantics(label: '$_plan\nDone', isButton: false, hasTapAction: false),
    );
    semantics.dispose();
  });
}
