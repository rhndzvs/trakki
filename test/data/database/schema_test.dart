import 'dart:io';

import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';

import '../test_harness.dart';
import 'generated/schema.dart';

/// Guards the shipped schema: a table change without a new schema version
/// and a new dump in drift_schemas/ fails here (AGENTS.md, Hard rules).
void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('the newest saved schema is the live schema version', () {
    final versions = Directory('drift_schemas')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .map(RegExp(r'^drift_schema_v(\d+)\.json$').firstMatch)
        .whereType<RegExpMatch>()
        .map((m) => int.parse(m.group(1)!))
        .toList()
      ..sort();
    final db = openTestDatabase();
    addTearDown(db.close);

    expect(versions, isNotEmpty);
    expect(versions.last, db.schemaVersion);
    expect(GeneratedHelper.versions.last, db.schemaVersion);
  });

  test('the live database matches the saved schema of its version', () async {
    final db = AppDatabase(await verifier.startAt(1));
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 1);
  });
}
