import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  test('the intro starts unseen and stays seen once marked', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final repo = AppStateRepository(db);

    expect(await repo.watchIntroSeen().first, isFalse);
    await repo.setIntroSeen();
    expect(await repo.watchIntroSeen().first, isTrue);
    // Marking it again is harmless.
    await repo.setIntroSeen();
    expect(await repo.watchIntroSeen().first, isTrue);
  });
  test('dismissed alerts are saved as a set and read back', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final repo = AppStateRepository(db);

    expect(await repo.watchDismissedAlerts().first, isEmpty);
    await repo.setDismissedAlerts({'b', 'a|x'});
    expect(await repo.watchDismissedAlerts().first, {'a|x', 'b'});
    await repo.setDismissedAlerts({'c'});
    expect(await repo.watchDismissedAlerts().first, {'c'});
    await repo.clearDismissedAlerts();
    expect(await repo.watchDismissedAlerts().first, isEmpty);
  });

  test('an unreadable saved value counts as nothing dismissed', () async {
    final db = testDatabase();
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO app_state (key, value) VALUES ('dismissed_alerts', '{oops')",
    );
    expect(await AppStateRepository(db).watchDismissedAlerts().first, isEmpty);
  });
}
