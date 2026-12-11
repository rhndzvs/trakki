import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/providers/clock_provider.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/today_provider.dart';

import 'plan_fixtures.dart';

/// "Today" in app tests unless a test passes its own: mid-November 2026, the
/// first month of the default internship.
final testToday = DateTime(2026, 11, 15);

/// Lets real database work finish, then settles the UI.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }
}

/// Pumps the whole app on a phone-sized screen, backed by [db].
///
/// [textScale] simulates a larger system font size; [width] and [height]
/// change the screen size, in logical pixels.
Future<void> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  List<Override> overrides = const [],
  DateTime? today,
  double textScale = 1,
  double? width,
  double? height,
}) async {
  const dpr = 2.625;
  tester.view.physicalSize = Size(
    (width ?? 1080 / dpr) * dpr,
    height == null ? 2400 : height * dpr,
  );
  tester.view.devicePixelRatio = dpr;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  // Unmount before the test's tearDown closes the database, even when the
  // test fails part way; otherwise closing waits on live queries.
  addTearDown(() => tester.pumpWidget(const SizedBox()));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWith((ref) => db),
        clockProvider.overrideWithValue(FixedClock(today ?? testToday)),
        todayProvider.overrideWithValue(today ?? testToday),
        ...overrides,
      ],
      child: const TrakkiApp(),
    ),
  );
  await settle(tester);
}

/// Removes the app (and its providers) before the database closes.
Future<void> unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

/// Taps a bottom navigation tab: Dashboard or Months.
Future<void> goToTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await settle(tester);
}

/// Opens Settings from the gear in the app bar.
Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await settle(tester);
}

/// Taps a button by its text, scrolling it into view first.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await settle(tester);
}

/// Moves on from a setup step: taps "Skip for now" on an empty daily rate
/// step, otherwise "Next".
Future<void> tapSetupNext(WidgetTester tester) async {
  final skip = find.text('Skip for now');
  await tapText(tester, skip.evaluate().isEmpty ? 'Next' : 'Skip for now');
}

/// From the first intro slide: skips the intro, so Setup opens.
Future<void> skipIntro(WidgetTester tester) => tapText(tester, 'Skip');

/// From the first setup step: keeps the default answers (typing
/// [dailyRate] if given), saves, and continues from the welcome screen to
/// the Dashboard.
Future<void> completeSetup(WidgetTester tester, {String? dailyRate}) async {
  await tapText(tester, 'Next'); // dates
  if (dailyRate != null) {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Daily rate (optional)'),
      dailyRate,
    );
  }
  await tapSetupNext(tester); // daily rate
  await tapText(tester, 'Next'); // commute
  await tapText(tester, 'Next'); // split
  await tapText(tester, 'Start planning');
  await tapText(tester, 'Go to Dashboard');
}
