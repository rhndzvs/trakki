import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:trakki/data/app_database.dart';

/// A fresh in-memory database for each test.
AppDatabase testDatabase() => AppDatabase(
  DatabaseConnection(
    NativeDatabase.memory(),
    // Avoids timers left pending when a test ends.
    closeStreamsSynchronously: true,
  ),
);
