import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import 'helpers/app_harness.dart';
import 'helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  testWidgets('first launch: setup creates the months and opens Dashboard', (
    tester,
  ) async {
    await pumpApp(tester, db);
    expect(find.text('Welcome to Trakki'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Daily rate (optional)'),
      '500',
    );
    await tester.ensureVisible(find.text('Start planning'));
    await tester.tap(find.text('Start planning'));
    await settle(tester);

    expect(find.text('Welcome to Trakki'), findsNothing);
    expect(find.text('Total Internship Allowance'), findsOneWidget);
    // 130 weekdays × ₱500.
    expect(find.text('₱65,000.00'), findsOneWidget);

    await goToTab(tester, 'Months');
    expect(find.text('Nov 3, 2026 – May 3, 2027 · 7 months'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    // ₱500 × 20 weekdays in November.
    expect(find.text('₱10,000.00'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('May 2027'), 300);
    expect(find.text('May 2027'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('returning user goes straight to Dashboard', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester, db);
    expect(find.text('Welcome to Trakki'), findsNothing);
    expect(find.text('Total Internship Allowance'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('bottom navigation reaches Months and Settings', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester, db);

    await goToTab(tester, 'Months');
    expect(find.text('Add daily rate'), findsWidgets);

    await goToTab(tester, 'Settings');
    expect(find.text('Save changes'), findsOneWidget);

    await goToTab(tester, 'Dashboard');
    expect(find.text('Total Internship Allowance'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Settings saves changes and keeps months', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester, db);
    await goToTab(tester, 'Settings');

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cost per onsite day'),
      '250',
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(find.text('Settings saved.'), findsOneWidget);

    final saved = await tester.runAsync(() => SettingsRepository(db).get());
    expect(saved!.commuteRatePerDay, 25000);
    await unmount(tester);
  });

  testWidgets('tapping a month card opens that month', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester, db);
    await goToTab(tester, 'Months');
    await tester.tap(find.text('December 2026'));
    await settle(tester);
    expect(find.text('Dec 1, 2026 – Dec 31, 2026'), findsOneWidget);
    expect(find.text('Allowance'), findsOneWidget);

    // Back returns to the list.
    await tester.pageBack();
    await settle(tester);
    expect(find.text('November 2026'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('editing a month updates the dashboard', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(
        db,
      ).save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000)),
    );
    await pumpApp(tester, db);
    // 8 onsite days × ₱220. Nothing on the dashboard shows it yet.
    final commuteTotal = find.text('₱1,760.00');
    expect(commuteTotal, findsNothing);

    await goToTab(tester, 'Months');
    await tester.tap(find.text('November 2026'));
    await settle(tester);
    final onsite = find.widgetWithText(TextFormField, 'Onsite days');
    await tester.ensureVisible(onsite);
    await tester.enterText(onsite, '8');
    await settle(tester);

    await goToTab(tester, 'Dashboard');
    expect(commuteTotal, findsOneWidget);
    await unmount(tester);
  });
}
