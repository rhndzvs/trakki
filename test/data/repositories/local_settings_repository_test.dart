import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/domain/models/app_settings.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalSettingsRepository repo;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    repo = LocalSettingsRepository(db, clock: clock.call, uuid: const Uuid());
  });

  tearDown(() => db.close());

  test('first read creates the defaults', () async {
    expect(await db.select(db.appSettingsTable).get(), isEmpty);

    final settings = await repo.get();

    expect(
      settings,
      const AppSettings(
        currencyCode: 'PHP',
        periodStartDay: 1,
        onboardingDone: false,
      ),
    );
  });

  test('repeated and parallel reads keep a single row', () async {
    await Future.wait([repo.get(), repo.get(), repo.watch().first]);
    await repo.get();

    expect(await db.select(db.appSettingsTable).get(), hasLength(1));
  });

  test('update changes only the given fields and stamps updated_at', () async {
    await repo.get();
    clock.advance();

    final updated = await repo.update(periodStartDay: 3, onboardingDone: true);

    expect(updated.periodStartDay, 3);
    expect(updated.onboardingDone, isTrue);
    expect(updated.currencyCode, 'PHP');
    final row = await db.select(db.appSettingsTable).getSingle();
    expect(row.updatedAt, clock.now);
    expect(row.updatedAt.isAfter(row.createdAt), isTrue);
  });

  test('watch emits the new value after an update', () async {
    final values = <int>[];
    final sub = repo.watch().listen((s) => values.add(s.periodStartDay));
    await pumpEventQueue();

    await repo.update(periodStartDay: 15);
    await pumpEventQueue();
    await sub.cancel();

    expect(values, [1, 15]);
  });

  test('updates the currency code', () async {
    final updated = await repo.update(currencyCode: 'USD');

    expect(updated.currencyCode, 'USD');
    expect((await repo.get()).currencyCode, 'USD');
  });

  test('rejects a currency code that is not three capital letters', () async {
    for (final code in ['', 'usd', 'US', 'USDT', 'P1P']) {
      expect(() => repo.update(currencyCode: code), throwsArgumentError);
    }
    expect((await repo.get()).currencyCode, 'PHP');
  });

  test('rejects a start day outside 1 to 28', () async {
    expect(() => repo.update(periodStartDay: 0), throwsRangeError);
    expect(() => repo.update(periodStartDay: 29), throwsRangeError);
    expect((await repo.get()).periodStartDay, 1);
  });
}
