import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;

import 'helpers/test_database.dart';

void main() {
  testWidgets('app starts, opens the database and shows setup status', (
    tester,
  ) async {
    final db = testDatabase();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWith((ref) => db)],
        child: const TrakkiApp(),
      ),
    );
    expect(find.text('Trakki'), findsOneWidget);

    // Let the database query finish.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text('Not set up yet.'), findsOneWidget);

    // Dispose the widget tree (and its providers) before the database closes.
    await tester.pumpWidget(const SizedBox());
  });
}
