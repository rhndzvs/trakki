import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';

import '../../../helpers/plan_store.dart';

void main() {
  late PlanStore store;
  setUp(() => store = PlanStore());
  tearDown(() => store.close());

  test('read gives every live record, or null before setup', () async {
    expect(await store.backup.read(), isNull);
    final seeded = await store.seed();
    final snapshot = (await store.backup.read())!;
    expect(snapshot.plan.id, seeded.plan.id);
    expect(snapshot.categories, hasLength(6));
    expect(snapshot.months, hasLength(2));
  });

  test(
    'deleteAll removes everything and returns to setup, not the intro',
    () async {
      final seeded = await store.seed();
      final month = seeded.month(2026, 12);
      await store.entries.add(
        monthId: month.id,
        categoryId: seeded['Food'].id,
        date: DateTime.utc(2026, 12, 2),
        note: '',
        amount: 1000,
      );
      final appState = AppStateRepository(store.db);
      await appState.setDismissedAlerts({'a'});

      await store.backup.deleteAll();

      expect(await store.backup.read(), isNull);
      expect(await store.db.select(store.db.planEntriesTable).get(), isEmpty);
      expect(await store.db.select(store.db.categoriesTable).get(), isEmpty);
      expect(await appState.watchIntroSeen().first, isTrue);
      expect(await appState.watchDismissedAlerts().first, isEmpty);
    },
  );
}
