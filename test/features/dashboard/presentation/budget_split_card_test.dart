import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';
import 'package:trakki/features/dashboard/presentation/split_donut.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> seed(WidgetTester tester, {int? rate = 50000}) =>
      tester.runAsync(
        () => SettingsRepository(db).save(
          BudgetSettings.defaults().copyWith(defaultDailyRate: () => rate),
        ),
      );

  Future<void> updateMonth(
    WidgetTester tester,
    int index,
    MonthInputs Function(MonthInputs) change,
  ) => tester.runAsync(() async {
    final m = (await MonthRepository(db).watchAll().first)[index];
    await MonthRepository(db).updateInputs(m.id, change(m.inputs));
  });

  /// Scrolls the split card into view.
  Future<void> showSplit(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.text('Budget split'), 300);
    await tester.scrollUntilVisible(find.byTooltip('Next month'), 200);
    await settle(tester);
  }

  testWidgets("opens on today's month with its allowance in the middle", (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db, today: DateTime(2026, 12, 10));
    await showSplit(tester);

    expect(find.text('December 2026'), findsOneWidget);
    // ₱500 × 23 weekdays.
    expect(find.text('₱11,500.00'), findsOneWidget);
    expect(find.byType(PieChart), findsOneWidget);
    // Legend: all four categories with budget and share.
    expect(find.text('₱1,760.00'), findsOneWidget); // commute, 15.3%
    expect(find.text('15.3%'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('outside the internship it opens on the nearest month', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db, today: DateTime(2027, 9, 1));
    await showSplit(tester);
    expect(find.text('May 2027'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('arrows switch month and stop at the ends', (tester) async {
    await seed(tester);
    await pumpApp(tester, db); // Nov 15, 2026: the first month
    await showSplit(tester);

    final prev = find.byTooltip('Previous month');
    final next = find.byTooltip('Next month');
    IconButton button(Finder f) => tester.widget<IconButton>(
      find.ancestor(of: f, matching: find.byType(IconButton)).first,
    );

    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('₱10,000.00'), findsOneWidget);
    expect(button(prev).onPressed, isNull);

    await tester.tap(next);
    await settle(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('₱11,500.00'), findsOneWidget);

    await tester.tap(prev);
    await settle(tester);
    expect(find.text('November 2026'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await tester.tap(next);
      await settle(tester);
    }
    expect(find.text('May 2027'), findsOneWidget);
    expect(button(next).onPressed, isNull);
    await unmount(tester);
  });

  testWidgets('the donut updates when the month changes elsewhere', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db);
    await showSplit(tester);
    expect(find.text('₱10,000.00'), findsOneWidget);

    await updateMonth(tester, 0, (i) => i.copyWith(dailyRate: () => 60000));
    await settle(tester);
    expect(find.text('₱12,000.00'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a month without a daily rate says what to do', (tester) async {
    await seed(tester, rate: null);
    await pumpApp(tester, db);
    await showSplit(tester);
    expect(find.byType(SplitDonut), findsNothing);
    expect(
      find.text(
        'No allowance in November yet. Add a daily rate to see how it is '
        'split.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Open November'));
    await settle(tester);
    expect(find.text('Nov 3, 2026 – Nov 30, 2026'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('an over-allocated month shows the error, not a donut', (
    tester,
  ) async {
    await seed(tester);
    await updateMonth(
      tester,
      0,
      (i) => i.copyWith(savingsPct: 50, wantsPct: 30),
    );
    await pumpApp(tester, db);
    await showSplit(tester);
    expect(find.byType(SplitDonut), findsNothing);
    expect(
      find.text(
        'Allocations total 110%. Reduce one category so the total is 100% '
        'or less.',
      ),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('screen readers hear the whole split', (tester) async {
    final semantics = tester.ensureSemantics();
    await seed(tester);
    await pumpApp(tester, db);
    await showSplit(tester);
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'^Donut chart of the budget split for November 2026\. '
          r'Allowance ₱10,000\.00\. Commute: ₱1,760\.00, 17\.6%\. '
          r'Savings: ₱4,120\.00, 41\.2%\. Wants: ₱1,648\.00, 16\.48%\. '
          r'Family Support: ₱2,472\.00, 24\.72%\.$',
        ),
      ),
      findsOneWidget,
    );
    semantics.dispose();
    await unmount(tester);
  });

  testWidgets('with reduce motion on, the donut does not animate', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await seed(tester);
    await pumpApp(tester, db);
    await showSplit(tester);
    expect(
      tester.widget<PieChart>(find.byType(PieChart)).duration,
      Duration.zero,
    );
    await unmount(tester);
  });
}
