import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_text_styles.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> seed(
    WidgetTester tester, {
    int? rate = 50000,
  }) => tester.runAsync(() async {
    await SettingsRepository(db)
        .save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => rate));
    if (rate == null) return;
    final months = await MonthRepository(db).watchAll().first;
    final nov = months.first;
    await MonthRepository(db)
        .updateInputs(nov.id, nov.inputs.copyWith(onsiteDays: 8));
    final entries = EntryRepository(db);
    Future<void> add(BudgetCategory c, int amount) => entries.add(
      nov.id,
      Entry(category: c, date: DateTime(2026, 11, 5), note: '', amount: amount),
    );
    await add(BudgetCategory.savings, 300000);
    await add(BudgetCategory.wants, 120000);
    await add(BudgetCategory.familySupport, 250000);
  });

  testWidgets('shows the five totals', (tester) async {
    await seed(tester);
    await pumpApp(tester, db);
    expect(find.text('Total Internship Allowance'), findsOneWidget);
    expect(find.text('₱65,000.00'), findsOneWidget);
    expect(find.text('₱1,760.00'), findsOneWidget); // 8 × ₱220 commute
    expect(find.text('₱3,000.00'), findsOneWidget); // savings
    expect(find.text('₱1,200.00'), findsOneWidget); // wants
    expect(find.text('₱2,500.00'), findsOneWidget); // family support
    await unmount(tester);
  });

  testWidgets('draws all four charts with legends and spoken summaries', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await seed(tester);
    await pumpApp(tester, db);

    // The list builds lazily, so check each chart once scrolled to it.
    for (final (start, chart, legend) in [
      (
        'Bar chart of monthly allowance. Nov: ₱10,000.00.',
        BarChart,
        'Allowance',
      ),
      (
        'Stacked bar chart of monthly expenses by category.',
        BarChart,
        'Family Support',
      ),
      ('Line chart of savings over the internship.', LineChart, 'Goal'),
      (
        'Grouped bar chart of budget versus actual for each category.',
        BarChart,
        'Actual (solid)',
      ),
    ]) {
      final label = find.bySemanticsLabel(RegExp(RegExp.escape(start)));
      await tester.scrollUntilVisible(label, 300);
      expect(label, findsOneWidget);
      expect(find.byType(chart), findsWidgets);
      expect(find.text(legend), findsWidgets);
    }
    semantics.dispose();
    await unmount(tester);
  });

  testWidgets('without a daily rate, charts show friendly empty states', (
    tester,
  ) async {
    await seed(tester, rate: null);
    await pumpApp(tester, db);
    expect(find.text('₱0.00'), findsNWidgets(5));
    expect(find.byType(BarChart, skipOffstage: false), findsNothing);
    expect(find.byType(LineChart, skipOffstage: false), findsNothing);
    expect(
      find.text(
        'Add a daily rate to your months to see your allowance.',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(find.text('Go to Months', skipOffstage: false), findsWidgets);
    await unmount(tester);
  });

  testWidgets('updates when a month changes elsewhere', (tester) async {
    await seed(tester);
    await pumpApp(tester, db);
    expect(find.text('₱1,760.00'), findsOneWidget);

    await tester.runAsync(() async {
      final nov = (await MonthRepository(db).watchAll().first).first;
      await MonthRepository(db)
          .updateInputs(nov.id, nov.inputs.copyWith(onsiteDays: 10));
    });
    await settle(tester);
    expect(find.text('₱2,200.00'), findsOneWidget); // 10 × ₱220
    await unmount(tester);
  });

  testWidgets('hero first, then the donut, then the whole-internship charts', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db, height: 4000);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;

    final hero = find.text('₱65,000.00');
    expect(tester.widget<Text>(hero).style, AppTextStyles.heroValue);
    expect(top('Total Internship Allowance'), lessThan(top('Budget split')));
    expect(top('Budget split'), lessThan(top('Whole internship')));
    expect(top('Whole internship'), lessThan(top('Monthly allowance')));
    expect(top('Monthly allowance'), lessThan(top('Budget vs actual')));
    await unmount(tester);
  });
}
