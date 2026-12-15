import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/database/app_database.dart';

/// Cleanup for widget tests that run on a real (in-memory) database
/// (AGENTS.md, Testing).
///
/// Why: when a test fails, flutter_test leaves the widget tree mounted. Its
/// database streams then keep the database busy, so closing the database
/// waits forever and the next test hangs until its timeout. Cleanup that
/// runs only at the end of the test body is skipped by a failure, so it is
/// registered with `addTearDown` as soon as each part exists:
///
/// 1. [closeDatabaseOnTearDown] right after the database is opened (in
///    `setUp` or the harness constructor).
/// 2. [unmountOnTearDown] right after the tree is pumped.
///
/// Tear-downs run in reverse order, so the tree is disposed and pumped
/// first, and the database closes last.

/// Lets database work and stream updates finish. Not `pumpAndSettle`: a
/// loading spinner animates forever.
Future<void> settleDatabase(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Unmounts the tree and lets its streams finish when the test ends, pass
/// or fail. Call right after `pumpWidget`. Calling it again (or unmounting
/// by hand first) is harmless.
void unmountOnTearDown(WidgetTester tester) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await settleDatabase(tester);
  });
}

/// Closes [db] when the test ends, after any tree registered later with
/// [unmountOnTearDown] is gone. [before] runs first (for example disposing
/// a `ProviderContainer` that reads the database).
void closeDatabaseOnTearDown(AppDatabase db, {void Function()? before}) {
  addTearDown(() async {
    before?.call();
    await db.close();
  });
}
