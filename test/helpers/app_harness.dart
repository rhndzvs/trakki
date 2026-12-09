import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/providers/database_provider.dart';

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
Future<void> pumpApp(WidgetTester tester, AppDatabase db) async {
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

/// Taps a bottom navigation tab: Dashboard, Months or Settings.
Future<void> goToTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await settle(tester);
}
