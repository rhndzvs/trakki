import 'package:drift/drift.dart';

import 'base_columns.dart';

/// A single live row holding app-wide preferences.
@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table with BaseColumns {
  @override
  String get tableName => 'app_settings';

  TextColumn get currencyCode => text().withDefault(const Constant('PHP'))();

  IntColumn get periodStartDay => integer().withDefault(const Constant(1))();

  @override
  List<String> get customConstraints => [
    'CHECK (period_start_day BETWEEN 1 AND 28)',
  ];

  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();

  /// What Home calls the user. Null when they gave no name. Schema 2.
  TextColumn get profileName => text().nullable()();

  /// `system`, `light`, or `dark`. Schema 3.
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
}
