import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/plan/backup/plan_backup_codec.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../../helpers/plan_store.dart';
import 'invalid_backups.dart';

final exportedAt = DateTime.utc(2026, 12, 15, 1);

void main() {
  late PlanStore store;
  late SeededPlan seeded;
  late PlanSnapshot snapshot;
  late String encoded;

  // Employee plan, Nov and Dec 2026: two Nov entries, a deleted Dec entry,
  // and Wants archived from Dec (it has a Nov entry).
  setUp(() async {
    store = PlanStore();
    seeded = await store.seed();
    final nov = seeded.month(2026, 11).id;
    final dec = seeded.month(2026, 12).id;
    await store.entries.add(
      monthId: nov,
      categoryId: seeded['Food'].id,
      date: DateTime(2026, 11, 4),
      note: 'Groceries',
      amount: 245050,
    );
    await store.entries.add(
      monthId: nov,
      categoryId: seeded['Wants'].id,
      date: DateTime(2026, 11, 8),
      note: '',
      amount: 99900,
    );
    final gone = await store.entries.add(
      monthId: dec,
      categoryId: seeded['Food'].id,
      date: DateTime(2026, 12, 2),
      note: 'Lunch',
      amount: 18000,
    );
    await store.entries.delete(gone.id);
    await store.categories.remove(seeded['Wants'].id);
    snapshot = (await store.backup.read())!;
    encoded = PlanBackupCodec.encode(snapshot, exportedAt: exportedAt);
  });
  tearDown(() => store.close());

  group('round trip', () {
    test('decode(encode(x)) encodes to the same file', () {
      final decoded = PlanBackupCodec.decode(encoded);
      expect(PlanBackupCodec.encode(decoded, exportedAt: exportedAt), encoded);
      expect(decoded.entries, hasLength(2));
      final wants = decoded.categories.firstWhere((c) => c.name == 'Wants');
      expect(wants.archivedFrom, const MonthRef(2026, 12));
      expect(decoded.months.last.inputFor(wants.id), isNull);
    });

    test('the file has the expected header and plain values', () {
      final json = jsonDecode(encoded) as Map<String, dynamic>;
      expect(json['format'], 'trakki-backup');
      expect(json['version'], 2);
      expect(json['exportedAt'], '2026-12-15T01:00:00.000Z');
      expect(json['plan']['startDate'], '2026-11-03');
      expect(json['plan']['defaultMonthlyIncome'], 2000000);
      expect((json['months'] as List).first['entries'].first['amount'], 245050);
    });

    test('replaceAll then read gives back the same backup', () async {
      final other = PlanStore();
      await other.seed(preset: PlanPreset.custom); // replaced entirely
      await other.backup.replaceAll(PlanBackupCodec.decode(encoded));
      final back = (await other.backup.read())!;
      expect(PlanBackupCodec.encode(back, exportedAt: exportedAt), encoded);
      expect((await other.plans.getActive())!.id, seeded.plan.id);
      await other.close();
    });

    test('decodeBytes reads UTF-8 bytes', () {
      final decoded = PlanBackupCodec.decodeBytes(utf8.encode(encoded));
      expect(decoded.plan.name, 'Salary');
    });
  });

  test('soft-deleted rows are left out of the file', () {
    final deletedEntry = snapshot.entries.first.copyWith(deletedAt: () => 1);
    final month = snapshot.months.first;
    final deletedInput = month.inputs.first.copyWith(deletedAt: () => 1);
    final withDeleted = PlanSnapshot(
      plan: snapshot.plan,
      categories: snapshot.categories,
      months: [
        month.copyWith(inputs: [deletedInput, ...month.inputs.skip(1)]),
        ...snapshot.months.skip(1),
      ],
      entries: [deletedEntry, ...snapshot.entries.skip(1)],
    );
    final text = PlanBackupCodec.encode(withDeleted, exportedAt: exportedAt);
    expect(text, isNot(contains(deletedEntry.id)));
    expect(text, isNot(contains(deletedInput.id)));
    expect(text, isNot(contains('deletedAt')));
  });

  group('replaceAll is all or nothing', () {
    test('an invalid snapshot changes nothing', () async {
      final bad = PlanSnapshot(
        plan: snapshot.plan,
        categories: const [],
        months: const [],
        entries: const [],
      );
      await expectLater(store.backup.replaceAll(bad), throwsArgumentError);
      final still = (await store.backup.read())!;
      expect(PlanBackupCodec.encode(still, exportedAt: exportedAt), encoded);
    });

    test('a failure halfway through rolls everything back', () async {
      final other = PlanStore();
      final kept = await other.seed(preset: PlanPreset.custom);
      await other.db.customStatement(
        "CREATE TRIGGER fail BEFORE INSERT ON plan_entries BEGIN SELECT RAISE(ABORT, 'boom'); END",
      );
      await expectLater(
        other.backup.replaceAll(PlanBackupCodec.decode(encoded)),
        throwsA(anything),
      );
      expect((await other.plans.getActive())!.id, kept.plan.id);
      expect(await other.categories.getAll(kept.plan.id), hasLength(2));
      await other.close();
    });
  });

  group('decode rejects', () {
    void rejects(String text, PlanBackupProblem problem) => expect(
      () => PlanBackupCodec.decode(text),
      throwsA(
        isA<PlanBackupException>().having((e) => e.problem, 'problem', problem),
      ),
    );

    test('files that are not JSON', () {
      rejects('', PlanBackupProblem.notJson);
      rejects('{"format": ', PlanBackupProblem.notJson);
      expect(
        () => PlanBackupCodec.decodeBytes([0xff, 0xfe, 0x00]),
        throwsA(
          isA<PlanBackupException>().having(
            (e) => e.problem,
            'problem',
            PlanBackupProblem.notJson,
          ),
        ),
      );
    });

    test('JSON that is not a Trakki backup', () {
      rejects('[]', PlanBackupProblem.notTrakki);
      rejects('"trakki-backup"', PlanBackupProblem.notTrakki);
      rejects('{"version": 2}', PlanBackupProblem.notTrakki);
      rejects('{"format": "other", "version": 2}', PlanBackupProblem.notTrakki);
    });

    test('format 1, newer versions and broken versions', () {
      rejects(
        '{"format": "trakki-backup", "version": 1}',
        PlanBackupProblem.unsupportedOldVersion,
      );
      rejects(
        '{"format": "trakki-backup", "version": 3}',
        PlanBackupProblem.newerVersion,
      );
      for (final v in ['"2"', '2.0', '0', '-1', 'null']) {
        rejects(
          '{"format": "trakki-backup", "version": $v}',
          PlanBackupProblem.invalidData,
        );
      }
    });

    test('files over 5 MiB', () {
      expect(
        () => PlanBackupCodec.decodeBytes(
          List.filled(PlanBackupCodec.maxBytes + 1, 32),
        ),
        throwsA(
          isA<PlanBackupException>().having(
            (e) => e.problem,
            'problem',
            PlanBackupProblem.tooLarge,
          ),
        ),
      );
    });

    test('but accepts what the app itself can save, like over-allocation', () {
      final json = jsonDecode(encoded) as Map<String, dynamic>;
      const Ids().input(json, 0, 'Food')['pct'] = 9000;
      final decoded = PlanBackupCodec.decode(jsonEncode(json));
      expect(decoded.months.first.inputFor(seeded['Food'].id)!.pct, 9000);
    });

    for (final MapEntry(key: name, value: breakIt) in invalidBackups.entries) {
      test(name, () {
        final json = jsonDecode(encoded) as Map<String, dynamic>;
        breakIt(json, const Ids());
        rejects(jsonEncode(json), PlanBackupProblem.invalidData);
      });
    }
  });
}
