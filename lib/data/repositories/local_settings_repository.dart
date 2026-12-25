import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/clock.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/app_theme_mode.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/validators/profile_validator.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  static final RegExp _currencyCodePattern = RegExp(r'^[A-Z]{3}$');

  SimpleSelectStatement<$AppSettingsTableTable, AppSettingsRow> _liveRow() =>
      _db.select(_db.appSettingsTable)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.asc(t.createdAt),
          (t) => OrderingTerm.asc(t.id),
        ])
        ..limit(1);

  /// Creates the default row if there is none. Runs in a database
  /// transaction so two quick first reads cannot create two rows.
  Future<AppSettingsRow> _ensureRow() => _db.transaction(() async {
    final existing = await _liveRow().getSingleOrNull();
    if (existing != null) {
      return existing;
    }
    final now = _clock().toUtc();
    return _db
        .into(_db.appSettingsTable)
        .insertReturning(
          AppSettingsTableCompanion.insert(
            id: _uuid.v4(),
            createdAt: now,
            updatedAt: now,
            currencyCode: const Value(AppSettings.defaultCurrencyCode),
            periodStartDay: const Value(AppSettings.defaultPeriodStartDay),
            onboardingDone: const Value(false),
          ),
        );
  });

  @override
  Stream<AppSettings> watch() async* {
    await _ensureRow();
    yield* _liveRow().watchSingle().map((row) => row.toDomain());
  }

  @override
  Future<AppSettings> get() async => (await _ensureRow()).toDomain();

  @override
  Future<AppSettings> update({
    String? currencyCode,
    int? periodStartDay,
    bool? onboardingDone,
    AppThemeMode? themeMode,
  }) async {
    if (currencyCode != null && !_currencyCodePattern.hasMatch(currencyCode)) {
      throw ArgumentError.value(
        currencyCode,
        'currencyCode',
        'must be three capital letters',
      );
    }
    if (periodStartDay != null &&
        (periodStartDay < AppSettings.minPeriodStartDay ||
            periodStartDay > AppSettings.maxPeriodStartDay)) {
      throw RangeError.range(
        periodStartDay,
        AppSettings.minPeriodStartDay,
        AppSettings.maxPeriodStartDay,
        'periodStartDay',
      );
    }
    final row = await _ensureRow();
    await (_db.update(
      _db.appSettingsTable,
    )..where((t) => t.id.equals(row.id))).write(
      AppSettingsTableCompanion(
        currencyCode: Value.absentIfNull(currencyCode),
        periodStartDay: Value.absentIfNull(periodStartDay),
        onboardingDone: Value.absentIfNull(onboardingDone),
        themeMode: Value.absentIfNull(themeModeToDb[themeMode]),
        updatedAt: Value(_clock().toUtc()),
      ),
    );
    return get();
  }

  @override
  Future<AppSettings> setProfileName(String? name) async {
    final cleaned = ProfileValidator.clean(name);
    if (cleaned != null && ProfileValidator.isTooLong(cleaned)) {
      throw ArgumentError.value(name, 'name', 'too long');
    }
    final row = await _ensureRow();
    await (_db.update(
      _db.appSettingsTable,
    )..where((t) => t.id.equals(row.id))).write(
      AppSettingsTableCompanion(
        profileName: Value(cleaned),
        updatedAt: Value(_clock().toUtc()),
      ),
    );
    return get();
  }
}
