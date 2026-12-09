import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import 'helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// Lets real database work finish, then settles the UI.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWith((ref) => db)],
        child: const TrakkiApp(),
      ),
    );
    await settle(tester);
  }

  /// Removes the app (and its providers) before the database closes.
  Future<void> unmount(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  testWidgets('first launch: setup creates the months and opens Months', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Welcome to Trakki'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Daily rate (optional)'),
      '500',
    );
    await tester.ensureVisible(find.text('Start planning'));
    await tester.tap(find.text('Start planning'));
    await settle(tester);

    expect(find.text('Welcome to Trakki'), findsNothing);
    expect(find.text('Months'), findsWidgets);
    expect(find.text('Nov 3, 2026 – May 3, 2027 · 7 months'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    // ₱500 × 20 weekdays in November.
    expect(find.text('₱10,000.00'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('May 2027'), 300);
    expect(find.text('May 2027'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('returning user goes straight to Months', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester);
    expect(find.text('Welcome to Trakki'), findsNothing);
    expect(find.text('Add daily rate'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('bottom navigation reaches Dashboard and Settings', (
    tester,
  ) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester);

    await tester.tap(find.text('Dashboard'));
    await settle(tester);
    expect(find.textContaining('Totals and charts'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(find.text('Save changes'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Settings saves changes and keeps months', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);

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
}
