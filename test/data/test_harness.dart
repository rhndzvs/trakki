import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/domain/validators/input_validators.dart';

/// A clock tests can move forward by hand.
class FakeClock {
  FakeClock([DateTime? start]) : now = start ?? DateTime.utc(2026, 11, 3, 9);

  DateTime now;

  DateTime call() => now;

  void advance([Duration by = const Duration(minutes: 1)]) {
    now = now.add(by);
  }
}

/// A fresh in-memory database. No files are touched.
AppDatabase openTestDatabase() {
  // Several test files open their own database in one isolate.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Matches a [ValidationException] carrying [error].
Matcher throwsInputValidation(ValidationError error) =>
    throwsA(isA<ValidationException>().having((e) => e.error, 'error', error));
