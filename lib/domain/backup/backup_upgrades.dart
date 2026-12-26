import '../models/app_settings.dart';
import '../validators/input_validators.dart';
import 'backup_document.dart';
import 'unit_cost_conversion.dart';

/// Turns a raw backup (the decoded JSON) of one version into the next, so
/// a file made by an older app still restores. `today` is the phone's day.
///
/// A step that throws refuses the file, and nothing is restored.
typedef BackupUpgradeStep = JsonMap Function(JsonMap raw, DateTime today);

/// Upgrade steps for older backup files (ARCHITECTURE.md, Backup and
/// restore).
///
/// The parser runs the steps on the raw JSON before it checks any row, one
/// version at a time, up to the versions this app knows. So the row checks
/// only ever see the current layout.
///
/// Every schema bump must add a step here: `schemaSteps[n]` turns the tables
/// of schema `n` into schema `n + 1` (for example, fill a new column with
/// its default) and sets `schemaVersion` to `n + 1`. A test fails when a
/// version below `AppDatabase.schemaVersion` has no step. Format steps work
/// the same way for changes to the file's own layout.
abstract final class BackupUpgrades {
  /// Keyed by the schema version the step upgrades from.
  static const Map<int, BackupUpgradeStep> schemaSteps = {
    1: _schema1To2,
    2: _schema2To3,
    3: _schema3To4,
    4: _schema4To5,
    5: _schema5To6,
    6: _schema6To7,
  };

  /// Schema 2 added `app_settings.profile_name`. Older files have no name.
  static JsonMap _schema1To2(JsonMap raw, DateTime today) =>
      _withSetting(raw, 2, 'profile_name', null);

  /// Schema 3 added `app_settings.theme_mode`. Older files follow the phone,
  /// as the app did then.
  static JsonMap _schema2To3(JsonMap raw, DateTime today) =>
      _withSetting(raw, 3, 'theme_mode', 'system');

  /// Schema 4 added accounts. Older files have none, and their transactions
  /// move no account.
  static JsonMap _schema3To4(JsonMap raw, DateTime today) {
    final upgraded = _withColumn(
      raw,
      4,
      BackupTables.transactions,
      'account_id',
      null,
    );
    return _withEmptyTables(upgraded, 4, const [
      BackupTables.accounts,
      BackupTables.accountCorrections,
    ]);
  }

  /// Schema 5 added transfers. Older files have none.
  static JsonMap _schema4To5(JsonMap raw, DateTime today) =>
      _withEmptyTables(raw, 5, const [BackupTables.transfers]);

  /// Schema 6 turned rate × quantity categories into Spending categories and
  /// their costs into expenses, exactly like the database migration (see
  /// [UnitCostConversion]). The rate and quantity fields leave the file, so
  /// their old rules are checked here: a bad value still refuses the file
  /// instead of losing a cost silently.
  static JsonMap _schema5To6(JsonMap raw, DateTime today) {
    final tables = raw['tables'];
    if (tables is! JsonMap) {
      return {...raw, 'schemaVersion': 6};
    }
    List<Object?> rowsOf(String table) => switch (tables[table]) {
      final List<Object?> rows => rows,
      _ => const [],
    };

    final labels = <Object?, String?>{};
    final categories = <Object?>[];
    for (final row in rowsOf(BackupTables.categories)) {
      if (row is! JsonMap) {
        categories.add(row);
        continue;
      }
      _wholeNumber(row, 'unit_rate_minor');
      final label = row['unit_label'];
      if (label is! String? ||
          (label?.trim().length ?? 0) > UnitCostConversion.maxUnitLabelLength) {
        throw FormatException('unit_label', label);
      }
      final converts = row['kind'] == UnitCostConversion.oldKind;
      if (converts) {
        labels[row['id']] = label;
      }
      categories.add(
        {...row, if (converts) 'kind': BackupValues.spending}
          ..remove('unit_rate_minor')
          ..remove('unit_label'),
      );
    }

    final startDay = _startDay(rowsOf(BackupTables.settings));
    final allocations = <Object?>[];
    final expenses = <JsonMap>[];
    for (final row in rowsOf(BackupTables.allocations)) {
      if (row is! JsonMap) {
        allocations.add(row);
        continue;
      }
      final units = _wholeNumber(row, 'units', max: InputValidators.maxUnits);
      final rate = _wholeNumber(row, 'unit_rate_minor');
      allocations.add(
        {...row}
          ..remove('units')
          ..remove('unit_rate_minor'),
      );
      final key = row['period_key'];
      if (!labels.containsKey(row['category_id']) || key is! String) {
        continue;
      }
      final expense = UnitCostConversion.expenseFor(
        periodKey: key,
        units: units,
        rateMinor: rate,
        unitLabel: labels[row['category_id']],
        startDay: startDay,
        today: today,
      );
      if (expense != null) {
        expenses.add({
          'id': row['id'],
          'created_at': row['updated_at'],
          'updated_at': row['updated_at'],
          'type': BackupValues.expense,
          'amount_minor': expense.amountMinor,
          'category_id': row['category_id'],
          'income_source_id': null,
          'occurred_on': expense.occurredOn,
          'note': expense.note,
          'account_id': null,
        });
      }
    }

    // A table that is missing stays missing, for the parser to refuse.
    return {
      ...raw,
      'schemaVersion': 6,
      'tables': {
        ...tables,
        if (tables[BackupTables.categories] is List<Object?>)
          BackupTables.categories: categories,
        if (tables[BackupTables.allocations] is List<Object?>)
          BackupTables.allocations: allocations,
        if (tables[BackupTables.transactions] is List<Object?>)
          BackupTables.transactions: [
            ...rowsOf(BackupTables.transactions),
            ...expenses,
          ],
      },
    };
  }

  /// Schema 7 added paydays and received pay. Older files have no set dates
  /// and no received pay. A source on an old transaction is cleared, as the
  /// database migration does, so that income keeps counting as one-off.
  static JsonMap _schema6To7(JsonMap raw, DateTime today) {
    var upgraded = raw;
    for (final (table, column) in const [
      (BackupTables.incomeSources, 'payday_first'),
      (BackupTables.incomeSources, 'payday_second'),
      (BackupTables.incomeSources, 'account_id'),
      (BackupTables.incomeSources, 'paydays_from'),
      (BackupTables.periodIncome, 'paydays'),
      (BackupTables.transactions, 'payday'),
      (BackupTables.transactions, 'income_source_id'),
    ]) {
      upgraded = _withColumn(upgraded, 7, table, column, null);
    }
    return _withEmptyTables(upgraded, 7, const [BackupTables.paydayAnswers]);
  }

  /// The start day in the settings row. A bad one gives 1: the parser refuses
  /// that file anyway, with the right reason.
  static int _startDay(List<Object?> settings) {
    final row = settings.isEmpty ? null : settings.first;
    final day = row is JsonMap ? row['period_start_day'] : null;
    return day is int &&
            day >= AppSettings.minPeriodStartDay &&
            day <= AppSettings.maxPeriodStartDay
        ? day
        : AppSettings.minPeriodStartDay;
  }

  /// A field that is empty or a whole number from 0 to [max].
  static int? _wholeNumber(JsonMap row, String key, {int? max}) {
    final value = row[key];
    if (value is! int? ||
        (value != null && (value < 0 || (max != null && value > max)))) {
      throw FormatException(key, value);
    }
    return value;
  }

  /// [raw] as schema [version], with new [names] tables that hold no rows.
  static JsonMap _withEmptyTables(
    JsonMap raw,
    int version,
    List<String> names,
  ) {
    final tables = raw['tables'];
    return {
      ...raw,
      'schemaVersion': version,
      if (tables is JsonMap)
        'tables': {
          ...tables,
          for (final name in names) name: const <Object?>[],
        },
    };
  }

  /// [raw] as schema [version], with [column] added to the settings row.
  static JsonMap _withSetting(
    JsonMap raw,
    int version,
    String column,
    Object? value,
  ) => _withColumn(raw, version, BackupTables.settings, column, value);

  /// [raw] as schema [version], with [column] set in every row of [table].
  /// Anything malformed is passed on as it is, for the parser to refuse.
  static JsonMap _withColumn(
    JsonMap raw,
    int version,
    String table,
    String column,
    Object? value,
  ) {
    final tables = raw['tables'];
    final rows = tables is JsonMap ? tables[table] : null;
    return {
      ...raw,
      'schemaVersion': version,
      if (tables is JsonMap && rows is List<Object?>)
        'tables': {
          ...tables,
          table: [
            for (final row in rows)
              row is JsonMap ? {...row, column: value} : row,
          ],
        },
    };
  }

  /// Keyed by the format version the step upgrades from. Empty while only
  /// format 1 exists.
  static const Map<int, BackupUpgradeStep> formatSteps = {};
}
