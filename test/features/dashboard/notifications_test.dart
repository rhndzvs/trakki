import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/budget/presentation/screens/budget_screen.dart';
import 'package:trakki/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:trakki/features/dashboard/presentation/screens/notifications_screen.dart';
import 'package:trakki/features/dashboard/presentation/screens/overview_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/notification_tile.dart';
import 'package:trakki/shared/widgets/buttons/app_icon_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/status_chip.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

/// ₱14,000 a month, the PRD 6.5 income without needing workdays.
const _salary = IncomeDraft(
  name: 'Salary',
  payModel: PayModel.fixed,
  amount: Money(1400000),
);

/// Home's bell and the Notifications screen (PRD 6.14), in the whole app.
void main() {
  late BudgetHarness h;

  // What fits at 2x depends on the real font.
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

  Future<void> launch(
    WidgetTester tester, {
    AsyncValue<DashboardView>? home,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
          if (home != null) dashboardSummaryProvider.overrideWithValue(home),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<String> spend(
    WidgetTester tester,
    String categoryName,
    int minor, {
    DateTime? on,
  }) async {
    final id = await h.categoryId(tester, categoryName);
    final saved = await h.run(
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
    return saved.id;
  }

  final bell = find.widgetWithIcon(AppIconButton, AppIcons.bell);

  /// The dot and the spoken count always go together.
  void expectBell(WidgetTester tester, int count) {
    final button = tester.widget<AppIconButton>(bell);
    expect(button.showDot, count > 0);
    expect(button.semanticLabel, switch (count) {
      0 => 'Notifications',
      1 => 'Notifications, 1 warning',
      _ => 'Notifications, $count warnings',
    });
  }

  Future<void> openNotifications(WidgetTester tester) async {
    await tester.tap(bell);
    await h.settle(tester);
    expect(find.byType(NotificationsScreen), findsOneWidget);
  }

  Future<void> goToTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await h.settle(tester);
  }

  int tab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  Finder inTiles(String text) => find.descendant(
    of: find.byType(NotificationTile),
    matching: find.text(text),
  );

  testWidgets('the dot and count follow the data', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    expectBell(tester, 0);

    final id = await spend(tester, 'Wants', 260000); // 92% of 2,800
    expectBell(tester, 1);
    await spend(tester, 'Family Support', 452000); // 320 over
    expectBell(tester, 2);

    // The open list is live too.
    await openNotifications(tester);
    expect(inTiles('92% used'), findsOneWidget);
    expect(inTiles('Over by ₱320.00'), findsOneWidget);
    await h.run(
      tester,
      () => h.data.read(transactionRepositoryProvider).delete(id),
    );
    await h.settle(tester);
    expect(inTiles('Wants'), findsNothing);
    expect(inTiles('Family Support'), findsOneWidget);
  });

  testWidgets('used up exactly, past the savings target, and last month are '
      'not warnings', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    await spend(tester, 'Wants', 280000);
    await spend(tester, 'Savings', 900000);
    await spend(tester, 'Wants', 999900, on: DateTime.utc(2026, 10, 10));
    expectBell(tester, 0);

    // The range on Insights never changes them.
    await goToTab(tester, 'Insights');
    await h.tapText(tester, 'All time');
    await goToTab(tester, 'Home');
    expectBell(tester, 0);

    await openNotifications(tester);
    expect(find.text(NotificationsScreen.emptyMessage), findsOneWidget);
    expect(find.byType(NotificationTile), findsNothing);
  });

  testWidgets('a plan over income comes first, in the words Budget uses', (
    tester,
  ) async {
    h.useTallPhone(tester);
    // The template plans ₱1,760 for commute before there is any income.
    await h.onboard(tester, income: null);
    await launch(tester);
    expectBell(tester, 1);
    await spend(tester, 'Wants', 100);
    expectBell(tester, 2);

    const message =
        'Your budget is ₱1,760.00 over your income. '
        'Lower an allocation to fix it.';
    await openNotifications(tester);
    expect(
      find.descendant(
        of: find.byType(NotificationTile).first,
        matching: find.text(message),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NotificationTile).first,
        matching: find.byIcon(AppIcons.warningOctagon),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(message));
    await h.settle(tester);
    expect(find.byType(BudgetScreen), findsOneWidget);
    expect(find.text(message), findsOneWidget);
    expect(BudgetHarness.tileText('Wants', 'Over by ₱1.00'), findsOneWidget);
  });

  testWidgets('an item is one button with an icon and its status', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    await spend(tester, 'Wants', 312000);
    await openNotifications(tester);

    expect(
      find.descendant(
        of: find.byType(StatusChip),
        matching: find.byIcon(AppIcons.warningOctagon),
      ),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(find.byType(NotificationTile)),
      isSemantics(
        label: 'Wants\nOver by ₱320.00',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('sits under Home, with no Add button, and Back returns', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    final add = find.byType(FloatingActionButton);
    expect(add, findsOneWidget);

    await openNotifications(tester);
    expect(tab(tester), 0);
    expect(add, findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await h.settle(tester);
    expect(find.byType(NotificationsScreen), findsNothing);
    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(add, findsOneWidget);

    // The phone's own Back.
    await openNotifications(tester);
    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expect(find.byType(NotificationsScreen), findsNothing);
  });

  testWidgets('an item opens Budget on the current period, and Back comes '
      'back', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    await spend(tester, 'Wants', 312000);

    await goToTab(tester, 'Budget');
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(find.text('Back to this period'), findsOneWidget);

    await goToTab(tester, 'Home');
    await openNotifications(tester);
    await tester.tap(inTiles('Wants'));
    await h.settle(tester);
    expect(find.byType(BudgetScreen), findsOneWidget);
    expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
    expect(find.text('Back to this period'), findsNothing);
    expect(BudgetHarness.tileText('Wants', 'Over by ₱320.00'), findsOneWidget);
    expect(tab(tester), 1);

    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expect(find.byType(BudgetScreen), findsNothing);
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(tab(tester), 0);
  });

  testWidgets('no dot while loading', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await launch(tester, home: const AsyncLoading());
    expectBell(tester, 0);
    await openNotifications(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(NotificationsScreen.emptyMessage), findsNothing);
  });

  testWidgets('no dot after an error, and the screen offers another try', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await launch(tester, home: AsyncError(StateError('no'), StackTrace.empty));
    expectBell(tester, 0);
    await openNotifications(tester);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text(NotificationsScreen.emptyMessage), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('320 dp at ${scale}x: a long name and big amounts fit', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await h.onboard(tester, income: null);
      final wants = await h.categoryId(tester, 'Wants');
      await h.run(
        tester,
        () => h.data
            .read(categoryRepositoryProvider)
            .rename(wants, 'Weekend trips and other things'),
      );
      await h.run(
        tester,
        () => h.data
            .read(allocationRepositoryProvider)
            .set(
              periodKey: '2026-11',
              categoryId: wants,
              mode: AllocationMode.fixed,
              value: 12345600,
            ),
      );
      await launch(tester);
      await spend(tester, 'Weekend trips and other things', 24691200);
      expect(tester.takeException(), isNull);

      await openNotifications(tester);
      expect(tester.takeException(), isNull);
      RenderParagraph paragraph(Finder f) => tester.renderObject(
        find.descendant(of: f, matching: find.byType(RichText)),
      );
      expect(paragraph(find.text('Notifications')).didExceedMaxLines, isFalse);

      await tester.scrollUntilVisible(
        inTiles('Over by ₱123,456.00'),
        100,
        scrollable: find
            .descendant(
              of: find.byType(NotificationsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tester.takeException(), isNull);
      // The amount is whole and on one line.
      const label = 'Over by ₱123,456.00';
      final status = paragraph(inTiles(label));
      expect(status.didExceedMaxLines, isFalse);
      final amount = status.getBoxesForSelection(
        TextSelection(
          baseOffset: label.indexOf('₱'),
          extentOffset: label.length,
        ),
      );
      expect(amount.map((b) => b.top).toSet(), hasLength(1));
    });
  }

  testWidgets('320 dp at 2x: the empty line fits', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await h.onboard(tester, income: _salary);
    await launch(tester);
    await openNotifications(tester);
    expect(find.text(NotificationsScreen.emptyMessage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
