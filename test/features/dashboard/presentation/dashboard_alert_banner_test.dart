import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/app_database.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/plan_store.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  // November 2026 with ₱500 × 20 days: Wants budget ₱1,648, Family Support
  // ₱2,472. "Today" is Nov 15, 2026 unless a test says otherwise.
  const familyOver = 'Family Support is ₱28.00 over budget this month.';
  const wantsNear = 'Wants spending is 91% of budget this month.';

  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    final store = PlanStore(db: db);
    await store.seedIntern();
    await store.addEntry(2026, 11, 'Wants', 150000);
    await store.addEntry(2026, 11, 'Family Support', 250000);
  });

  Finder dismiss() => find.byTooltip('Dismiss');

  testWidgets('shows the most urgent issue with a next step', (tester) async {
    await seed(tester);
    await pumpApp(tester, db);

    expect(find.text(familyOver), findsOneWidget);
    expect(
      find.text('Hold back on Family Support for the rest of the month.'),
      findsOneWidget,
    );
    expect(find.text('Open November'), findsOneWidget);
    // It is the first thing on the screen.
    expect(
      tester.getTopLeft(find.text(familyOver)).dy,
      lessThan(tester.getTopLeft(find.text('Total Internship Allowance')).dy),
    );
    await unmount(tester);
  });

  testWidgets('closing it shows the next issue, then nothing', (tester) async {
    await seed(tester);
    await pumpApp(tester, db);

    await tester.tap(dismiss());
    await settle(tester);
    expect(find.text(familyOver), findsNothing);
    expect(find.text(wantsNear), findsOneWidget);
    expect(
      find.text('Spend carefully on Wants until the month ends.'),
      findsOneWidget,
    );

    await tester.tap(dismiss());
    await settle(tester);
    expect(find.text(wantsNear), findsNothing);
    expect(dismiss(), findsNothing);
    await unmount(tester);
  });

  testWidgets('a closed alert stays closed after the app reopens', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db);
    await tester.tap(dismiss());
    await settle(tester);

    await unmount(tester);
    await pumpApp(tester, db);
    expect(find.text(familyOver), findsNothing);
    expect(find.text(wantsNear), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a closed alert comes back when its numbers change', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db);
    await tester.tap(dismiss());
    await settle(tester);
    expect(find.text(familyOver), findsNothing);

    await tester.runAsync(
      () => PlanStore(db: db).addEntry(2026, 11, 'Family Support', 10000),
    );
    await settle(tester);
    expect(
      find.text('Family Support is ₱128.00 over budget this month.'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('the action opens the month the alert is about', (tester) async {
    await seed(tester);
    await pumpApp(tester, db);
    await tester.tap(find.text('Open November'));
    await settle(tester);
    expect(find.text('Nov 3, 2026 – Nov 30, 2026'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('spending warnings from past months are not shown', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db, today: DateTime(2026, 12, 10));
    expect(find.text(familyOver), findsNothing);
    expect(find.textContaining('over budget'), findsNothing);
    expect(dismiss(), findsNothing);
    await unmount(tester);
  });

  testWidgets('no alert when nothing needs attention', (tester) async {
    await tester.runAsync(() => PlanStore(db: db).seedIntern(dailyRate: null));
    await pumpApp(tester, db);
    expect(dismiss(), findsNothing);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    await unmount(tester);
  });
}
