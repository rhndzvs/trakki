import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/messages/validation_messages.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/plan_store.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester) async {
    await tester.runAsync(() => PlanStore(db: db).seedIntern());
    await pumpApp(tester, db);
    await openSettings(tester);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<Plan> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => PlanStore(db: db).activePlan))!;

  Future<int?> wantsPct(WidgetTester tester) async {
    final wants = await tester.runAsync(
      () => PlanStore(db: db).category('Wants'),
    );
    return (wants!.rule as PercentRule).defaultPct;
  }

  testWidgets('groups rows under Internship, Data and App with summaries', (
    tester,
  ) async {
    await open(tester);

    for (final group in ['Internship', 'Data', 'App']) {
      expect(find.text(group), findsOneWidget);
    }
    expect(find.text('Nov 3, 2026 – May 3, 2027'), findsOneWidget);
    expect(find.text('₱500.00 for new months'), findsOneWidget);
    expect(find.text('₱220.00 a day, up to ₱1,760.00 a month'), findsOneWidget);
    expect(
      find.text('Savings 30% · Wants 20% · Family Support 30%'),
      findsOneWidget,
    );
    for (final row in [
      'Export backup',
      'Import backup',
      'Reset all data',
      'Replay intro',
    ]) {
      expect(find.text(row), findsOneWidget);
    }
    // Every row has a chevron.
    expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(8));
  });

  testWidgets('each Internship row opens its own editor', (tester) async {
    await open(tester);
    final editors = {
      'Internship dates': 'Start date',
      'Daily rate': 'Daily rate (optional)',
      'Commute': 'Cost per onsite day',
      'Budget split': 'Wants',
    };
    for (final MapEntry(key: row, value: fieldLabel) in editors.entries) {
      await tapText(tester, row);
      // The app bar names the part, and only its fields are shown.
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(row)),
        findsOneWidget,
      );
      expect(find.text(fieldLabel), findsWidgets);
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.byType(TextFormField).evaluate().length, lessThan(4));

      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      expect(find.text('Replay intro'), findsOneWidget);
    }
  });

  testWidgets('saving an editor keeps the other settings and the months', (
    tester,
  ) async {
    await open(tester);
    final monthsBefore = await tester.runAsync(() async {
      final store = PlanStore(db: db);
      return store.months.getAll((await store.activePlan).id);
    });

    await tapText(tester, 'Commute');
    await tester.enterText(field('Monthly commute limit'), '2000');
    await tapText(tester, 'Save changes');

    // Back on the list, with the new summary and a confirmation.
    expect(find.text('Settings saved.'), findsOneWidget);
    expect(find.text('₱220.00 a day, up to ₱2,000.00 a month'), findsOneWidget);
    final s = await saved(tester);
    final commute = await tester.runAsync(
      () => PlanStore(db: db).category('Commute'),
    );
    expect(
      commute!.rule,
      const PerDayRule(ratePerDay: 22000, monthlyCap: 200000),
    );
    expect(s.defaultDailyRate, 50000);
    expect(s.startDate, DateTime.utc(2026, 11, 3));
    expect(await wantsPct(tester), 2000);
    final monthsAfter = await tester.runAsync(() async {
      final store = PlanStore(db: db);
      return store.months.getAll((await store.activePlan).id);
    });
    expect(monthsAfter!.length, monthsBefore!.length);
  });

  testWidgets('an editor uses the same validation and saves nothing invalid', (
    tester,
  ) async {
    await open(tester);

    await tapText(tester, 'Budget split');
    await tester.enterText(field('Wants'), '60');
    await tapText(tester, 'Save changes');

    expect(find.text(ValidationMessages.fixFields), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget); // still editing
    expect(await wantsPct(tester), 2000);

    await tester.enterText(field('Wants'), 'abc');
    await tapText(tester, 'Save changes');
    expect(find.text('Save changes'), findsOneWidget);
    expect(await wantsPct(tester), 2000);
  });

  testWidgets('clearing the daily rate shows "Not set yet"', (tester) async {
    await open(tester);
    await tapText(tester, 'Daily rate');
    await tester.enterText(field('Daily rate (optional)'), '');
    await tapText(tester, 'Save changes');

    expect(find.text('Not set yet'), findsOneWidget);
    expect((await saved(tester)).defaultDailyRate, isNull);
  });

  testWidgets('Settings and an editor pass the accessibility guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tapText(tester, 'Budget split');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('at twice the text size, the list and editors do not overflow', (
    tester,
  ) async {
    await tester.runAsync(() => PlanStore(db: db).seedIntern());
    await pumpApp(tester, db, textScale: 2);
    await openSettings(tester);
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Commute');
    expect(tester.takeException(), isNull);
  });
}
