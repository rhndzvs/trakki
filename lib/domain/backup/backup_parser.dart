import 'dart:convert';

import '../../core/money/currencies.dart';
import '../../core/utils/date_only.dart';
import '../models/allocation.dart';
import '../models/app_settings.dart';
import '../models/paydays.dart';
import '../validators/account_validator.dart';
import '../validators/category_validator.dart';
import '../validators/income_validator.dart';
import '../validators/input_validators.dart';
import '../validators/profile_validator.dart';
import '../validators/transaction_validator.dart';
import 'backup_document.dart';
import 'backup_upgrades.dart';

/// Why a file was refused. The UI turns each into plain language.
enum BackupProblem {
  /// Over [BackupFormat.maxBytes].
  tooLarge,

  /// Not text that parses as JSON.
  notJson,

  /// JSON, but not a Trakki backup (no or wrong format marker).
  notTrakkiBackup,

  /// Made by a newer app (format or schema). The user must update.
  newerVersion,

  /// An older version with no upgrade step, or a version below 1.
  unknownVersion,

  /// A table is not in the file.
  missingTable,

  /// A field is missing or has the wrong type.
  badField,

  /// A field has the right type but breaks a rule (a negative amount, an
  /// unknown enum value, a bad date, a name too long).
  badValue,

  /// Two rows of one table share an id.
  duplicateId,

  /// Two live rows share a key the database keeps unique, such as two
  /// allocations for one category in one period.
  duplicateLiveKey,

  /// A row points at a row the file does not have.
  missingReference,

  /// The settings table has no row.
  settingsMissing,
}

sealed class BackupParseResult {
  const BackupParseResult();
}

final class BackupValid extends BackupParseResult {
  const BackupValid(this.document);

  final BackupDocument document;
}

final class BackupInvalid extends BackupParseResult {
  const BackupInvalid(this.problem, this.detail);

  final BackupProblem problem;

  /// Where and what, for logs and tests (`transactions[3].category_id: ...`).
  /// Not shown to the user.
  final String detail;

  @override
  String toString() => 'BackupInvalid(${problem.name}: $detail)';
}

class _Invalid implements Exception {
  const _Invalid(this.problem, this.detail);

  final BackupProblem problem;
  final String detail;
}

/// Reads and checks a backup file (ARCHITECTURE.md, Backup and restore).
/// Pure Dart. Never throws: every problem comes back as [BackupInvalid].
abstract final class BackupParser {
  static final RegExp _periodKey = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  /// [currentSchemaVersion] is the app's database schema version. The step
  /// maps default to [BackupUpgrades]; tests pass their own. [today] is the
  /// phone's day (`DateOnly.today`), for the steps that date something.
  static BackupParseResult parse(
    String text, {
    required int currentSchemaVersion,
    required DateTime today,
    Map<int, BackupUpgradeStep> schemaSteps = BackupUpgrades.schemaSteps,
    Map<int, BackupUpgradeStep> formatSteps = BackupUpgrades.formatSteps,
  }) {
    try {
      return BackupValid(
        _parse(text, currentSchemaVersion, today, schemaSteps, formatSteps),
      );
    } on _Invalid catch (e) {
      return BackupInvalid(e.problem, e.detail);
    } on Object catch (e) {
      // A safety net: a check that slipped through must still refuse the
      // file instead of crashing the screen.
      return BackupInvalid(BackupProblem.badValue, '$e');
    }
  }

  /// The UTF-8 size of [text] without copying it when it is clearly small
  /// or clearly too big. One UTF-16 unit is 1 to 3 UTF-8 bytes.
  static bool isTooLarge(String text) {
    if (text.length > BackupFormat.maxBytes) {
      return true;
    }
    if (text.length * 3 <= BackupFormat.maxBytes) {
      return false;
    }
    return utf8.encode(text).length > BackupFormat.maxBytes;
  }

  static BackupDocument _parse(
    String text,
    int currentSchemaVersion,
    DateTime today,
    Map<int, BackupUpgradeStep> schemaSteps,
    Map<int, BackupUpgradeStep> formatSteps,
  ) {
    if (isTooLarge(text)) {
      throw const _Invalid(BackupProblem.tooLarge, 'over the size limit');
    }
    final body = text.startsWith('\uFEFF') ? text.substring(1) : text;

    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException catch (e) {
      throw _Invalid(BackupProblem.notJson, e.message);
    }
    if (decoded is! Map<String, Object?> ||
        decoded['format'] != BackupFormat.marker) {
      throw const _Invalid(BackupProblem.notTrakkiBackup, 'no format marker');
    }

    var raw = decoded;
    raw = _upgrade(
      raw,
      field: 'formatVersion',
      current: BackupFormat.formatVersion,
      today: today,
      steps: formatSteps,
    );
    raw = _upgrade(
      raw,
      field: 'schemaVersion',
      current: currentSchemaVersion,
      today: today,
      steps: schemaSteps,
    );

    final header = _Row('header', 0, raw);
    final appVersion = header.str('appVersion');
    final exportedAt = header.timestamp('exportedAt');

    final tables = raw['tables'];
    if (tables is! Map<String, Object?>) {
      throw const _Invalid(BackupProblem.missingTable, 'no tables');
    }
    List<_Row> rowsOf(String table) {
      final list = tables[table];
      if (list is! List<Object?>) {
        throw _Invalid(BackupProblem.missingTable, table);
      }
      return [
        for (var i = 0; i < list.length; i++)
          switch (list[i]) {
            final Map<String, Object?> map => _Row(table, i, map),
            _ => throw _Invalid(
              BackupProblem.badField,
              '$table[$i]: not an object',
            ),
          },
      ];
    }

    // Every table must be there before any row is read.
    final rows = {for (final t in BackupTables.all) t: rowsOf(t)};

    final settingsRows = [
      for (final r in rows[BackupTables.settings]!) _settings(r),
    ];
    final sources = [
      for (final r in rows[BackupTables.incomeSources]!) _incomeSource(r),
    ];
    final periodIncome = [
      for (final r in rows[BackupTables.periodIncome]!) _periodIncome(r),
    ];
    final categories = [
      for (final r in rows[BackupTables.categories]!) _category(r),
    ];
    final budgets = [
      for (final r in rows[BackupTables.periodBudgets]!) _periodBudget(r),
    ];
    final allocations = [
      for (final r in rows[BackupTables.allocations]!) _allocation(r),
    ];
    final accounts = [
      for (final r in rows[BackupTables.accounts]!) _account(r),
    ];
    final corrections = [
      for (final r in rows[BackupTables.accountCorrections]!) _correction(r),
    ];
    final transactions = [
      for (final r in rows[BackupTables.transactions]!) _transaction(r),
    ];
    final transfers = [
      for (final r in rows[BackupTables.transfers]!) _transfer(r),
    ];
    final answers = [
      for (final r in rows[BackupTables.paydayAnswers]!) _paydayAnswer(r),
    ];

    if (settingsRows.isEmpty) {
      throw const _Invalid(BackupProblem.settingsMissing, 'app_settings');
    }
    if (settingsRows.length > 1) {
      throw const _Invalid(BackupProblem.badValue, 'app_settings: two rows');
    }

    final sourceIds = _uniqueIds(BackupTables.incomeSources, sources);
    final categoryIds = _uniqueIds(BackupTables.categories, categories);
    _uniqueIds(BackupTables.settings, settingsRows);
    _uniqueIds(BackupTables.periodIncome, periodIncome);
    _uniqueIds(BackupTables.periodBudgets, budgets);
    _uniqueIds(BackupTables.allocations, allocations);
    final accountIds = _uniqueIds(BackupTables.accounts, accounts);
    _uniqueIds(BackupTables.accountCorrections, corrections);
    _uniqueIds(BackupTables.transactions, transactions);
    _uniqueIds(BackupTables.transfers, transfers);
    _uniqueIds(BackupTables.paydayAnswers, answers);

    _uniqueKeys(
      BackupTables.periodIncome,
      periodIncome.map((r) => '${r.periodKey}|${r.incomeSourceId}'),
    );
    _uniqueKeys(BackupTables.periodBudgets, budgets.map((r) => r.periodKey));
    _uniqueKeys(
      BackupTables.allocations,
      allocations.map((r) => '${r.periodKey}|${r.categoryId}'),
    );
    // One payday can never be received twice.
    _uniqueKeys(BackupTables.transactions, [
      for (final r in transactions)
        if (r.payday != null) '${r.payday}|${r.incomeSourceId}',
    ]);
    _uniqueKeys(
      BackupTables.paydayAnswers,
      answers.map((r) => '${r.payday}|${r.incomeSourceId}'),
    );

    for (final (i, r) in sources.indexed) {
      _reference(accountIds, r.accountId, 'income_sources[$i]');
    }
    for (final (i, r) in answers.indexed) {
      _reference(sourceIds, r.incomeSourceId, 'payday_answers[$i]');
    }

    for (final (i, r) in periodIncome.indexed) {
      _reference(sourceIds, r.incomeSourceId, 'period_income[$i]');
    }
    for (final (i, r) in allocations.indexed) {
      _reference(categoryIds, r.categoryId, 'allocations[$i]');
    }
    for (final (i, r) in corrections.indexed) {
      _reference(accountIds, r.accountId, 'account_corrections[$i]');
    }
    final savingsIds = {
      for (final c in categories)
        if (c.kind == BackupValues.savings) c.id,
    };
    for (final (i, r) in transactions.indexed) {
      _reference(categoryIds, r.categoryId, 'transactions[$i]');
      _reference(sourceIds, r.incomeSourceId, 'transactions[$i]');
      _reference(accountIds, r.accountId, 'transactions[$i]');
      if (r.accountId != null && savingsIds.contains(r.categoryId)) {
        throw _Invalid(
          BackupProblem.badValue,
          'transactions[$i].account_id: a savings deposit has no account',
        );
      }
    }

    for (final (i, r) in transfers.indexed) {
      _reference(accountIds, r.fromAccountId, 'transfers[$i]');
      _reference(accountIds, r.toAccountId, 'transfers[$i]');
    }

    return BackupDocument(
      formatVersion: BackupFormat.formatVersion,
      schemaVersion: currentSchemaVersion,
      appVersion: appVersion,
      exportedAt: exportedAt,
      settings: settingsRows.single,
      incomeSources: sources,
      periodIncome: periodIncome,
      categories: categories,
      periodBudgets: budgets,
      allocations: allocations,
      accounts: accounts,
      accountCorrections: corrections,
      transactions: transactions,
      transfers: transfers,
      paydayAnswers: answers,
    );
  }

  /// Reads the version in [field], refuses newer and unknown versions, and
  /// runs the steps from it up to [current].
  static JsonMap _upgrade(
    JsonMap raw, {
    required String field,
    required int current,
    required DateTime today,
    required Map<int, BackupUpgradeStep> steps,
  }) {
    final version = raw[field];
    if (version is! int) {
      throw _Invalid(BackupProblem.badField, '$field: expected a whole number');
    }
    if (version > current) {
      throw _Invalid(BackupProblem.newerVersion, '$field $version > $current');
    }
    if (version < 1) {
      throw _Invalid(BackupProblem.unknownVersion, '$field $version');
    }
    var upgraded = raw;
    for (var v = version; v < current; v++) {
      final step = steps[v];
      if (step == null) {
        throw _Invalid(BackupProblem.unknownVersion, '$field $v: no step');
      }
      upgraded = step(upgraded, today);
    }
    return upgraded;
  }

  static Set<String> _uniqueIds(String table, List<BackupRow> rows) {
    final ids = <String>{};
    for (final row in rows) {
      if (!ids.add(row.id)) {
        throw _Invalid(BackupProblem.duplicateId, '$table: ${row.id}');
      }
    }
    return ids;
  }

  static void _uniqueKeys(String table, Iterable<String> keys) {
    final seen = <String>{};
    for (final key in keys) {
      if (!seen.add(key)) {
        throw _Invalid(BackupProblem.duplicateLiveKey, '$table: $key');
      }
    }
  }

  static void _reference(Set<String> ids, String? id, String where) {
    if (id != null && !ids.contains(id)) {
      throw _Invalid(BackupProblem.missingReference, '$where: $id');
    }
  }

  static BackupSettings _settings(_Row r) {
    final currency = r.str('currency_code');
    if (!Currencies.all.any((c) => c.code == currency)) {
      r.fail('currency_code', 'unknown currency');
    }
    final startDay = r.integer('period_start_day');
    if (startDay < AppSettings.minPeriodStartDay ||
        startDay > AppSettings.maxPeriodStartDay) {
      r.fail('period_start_day', 'must be 1 to 28');
    }
    final profileName = ProfileValidator.clean(r.optStr('profile_name'));
    // Not the shorter typing limit: older names must still restore.
    if (profileName != null &&
        profileName.length > ProfileValidator.maxStoredNameLength) {
      r.fail('profile_name', 'too long');
    }
    return BackupSettings(
      id: r.id(),
      createdAt: r.timestamp('created_at'),
      updatedAt: r.timestamp('updated_at'),
      currencyCode: currency,
      periodStartDay: startDay,
      onboardingDone: r.boolean('onboarding_done'),
      profileName: profileName,
      themeMode: r.oneOf('theme_mode', BackupValues.themeModes),
    );
  }

  static BackupIncomeSource _incomeSource(_Row r) {
    final starts = r.periodKey('starts_in_period');
    final ends = r.optPeriodKey('ends_in_period');
    if (ends != null && ends.compareTo(starts) < 0) {
      r.fail('ends_in_period', 'before starts_in_period');
    }
    final paydays = Paydays.fromDays(
      r.optInt('payday_first'),
      r.optInt('payday_second'),
    );
    final paydayError = IncomeValidator.paydays(paydays);
    if (paydayError != null) {
      r.fail('payday_first', paydayError.name);
    }
    final paydaysFrom = r.optDate('paydays_from');
    if (paydays.isSet && paydaysFrom == null) {
      r.fail('paydays_from', 'needed with a payday');
    }
    return BackupIncomeSource(
      id: r.id(),
      createdAt: r.timestamp('created_at'),
      updatedAt: r.timestamp('updated_at'),
      // Setup once saved names of any length, so a long one is shortened
      // instead of refusing the user's own backup.
      name: IncomeValidator.shortenName(r.name('name')),
      payModel: r.oneOf('pay_model', BackupValues.payModels),
      amountMinor: r.nonNegative('amount_minor'),
      archived: r.boolean('archived'),
      startsInPeriod: starts,
      endsInPeriod: ends,
      paydayFirst: paydays.first,
      paydaySecond: paydays.second,
      accountId: r.optStr('account_id'),
      paydaysFrom: paydaysFrom,
    );
  }

  static BackupPeriodIncome _periodIncome(_Row r) {
    final paydays = r.optInt('paydays');
    if (paydays != null && (paydays < 1 || paydays > 2)) {
      r.fail('paydays', 'must be 1 or 2');
    }
    return BackupPeriodIncome(
      id: r.id(),
      createdAt: r.timestamp('created_at'),
      updatedAt: r.timestamp('updated_at'),
      periodKey: r.periodKey('period_key'),
      incomeSourceId: r.str('income_source_id'),
      amountMinor: r.nonNegative('amount_minor'),
      units: r.units('units'),
      paydays: paydays,
    );
  }

  static BackupPaydayAnswer _paydayAnswer(_Row r) => BackupPaydayAnswer(
    id: r.id(),
    createdAt: r.timestamp('created_at'),
    updatedAt: r.timestamp('updated_at'),
    incomeSourceId: r.str('income_source_id'),
    payday: r.date('payday'),
    hiddenOn: r.optDate('hidden_on'),
    skipped: r.boolean('skipped'),
  );

  static BackupCategory _category(_Row r) => BackupCategory(
    id: r.id(),
    createdAt: r.timestamp('created_at'),
    updatedAt: r.timestamp('updated_at'),
    name: r.name('name', maxLength: CategoryValidator.maxNameLength),
    kind: r.oneOf('kind', BackupValues.categoryKinds),
    // Unknown icon and color keys are kept: screens fall back to a
    // default, and a newer app may have added keys this one lacks.
    iconKey: r.str('icon_key'),
    colorKey: r.str('color_key'),
    sortOrder: r.integer('sort_order'),
    archived: r.boolean('archived'),
  );

  static BackupPeriodBudget _periodBudget(_Row r) => BackupPeriodBudget(
    id: r.id(),
    createdAt: r.timestamp('created_at'),
    updatedAt: r.timestamp('updated_at'),
    periodKey: r.periodKey('period_key'),
    addUnallocatedToSavings: r.boolean('add_unallocated_to_savings'),
  );

  static BackupAllocation _allocation(_Row r) {
    final mode = r.oneOf('mode', BackupValues.allocationModes);
    final value = r.integer('value');
    final error = InputValidators.allocationValue(
      mode == BackupValues.percent
          ? AllocationMode.percent
          : AllocationMode.fixed,
      value,
    );
    if (error != null) {
      r.fail('value', error.name);
    }
    return BackupAllocation(
      id: r.id(),
      createdAt: r.timestamp('created_at'),
      updatedAt: r.timestamp('updated_at'),
      periodKey: r.periodKey('period_key'),
      categoryId: r.str('category_id'),
      mode: mode,
      value: value,
    );
  }

  static BackupAccount _account(_Row r) => BackupAccount(
    id: r.id(),
    createdAt: r.timestamp('created_at'),
    updatedAt: r.timestamp('updated_at'),
    name: r.name('name', maxLength: AccountValidator.maxNameLength),
    // Unknown keys are kept, like a category's.
    iconKey: r.str('icon_key'),
    openingAmountMinor: r.nonNegative('opening_amount_minor'),
    archived: r.boolean('archived'),
  );

  static BackupAccountCorrection _correction(_Row r) {
    final amount = r.integer('amount_minor');
    if (amount == 0) {
      r.fail('amount_minor', 'must not be zero');
    }
    return BackupAccountCorrection(
      id: r.id(),
      createdAt: r.timestamp('created_at'),
      updatedAt: r.timestamp('updated_at'),
      accountId: r.str('account_id'),
      amountMinor: amount,
      occurredOn: r.date('occurred_on'),
    );
  }

  static BackupTransfer _transfer(_Row r) {
    final from = r.str('from_account_id');
    final to = r.str('to_account_id');
    if (from == to) {
      r.fail('to_account_id', 'the same account twice');
    }
    final amount = r.integer('amount_minor');
    if (amount <= 0) {
      r.fail('amount_minor', 'must be more than zero');
    }
    return BackupTransfer(
      id: r.id(),
      createdAt: r.timestamp('created_at'),
      updatedAt: r.timestamp('updated_at'),
      fromAccountId: from,
      toAccountId: to,
      amountMinor: amount,
      occurredOn: r.date('occurred_on'),
    );
  }

  static BackupTransaction _transaction(_Row r) {
    final type = r.oneOf('type', BackupValues.transactionTypes);
    final amount = r.integer('amount_minor');
    if (amount <= 0) {
      r.fail('amount_minor', 'must be more than zero');
    }
    final categoryId = r.optStr('category_id');
    if (type == BackupValues.expense && categoryId == null) {
      r.fail('category_id', 'an expense needs a category');
    }
    if (type == BackupValues.income && categoryId != null) {
      r.fail('category_id', 'income has no category');
    }
    final incomeSourceId = r.optStr('income_source_id');
    if (type == BackupValues.expense && incomeSourceId != null) {
      r.fail('income_source_id', 'an expense has no income source');
    }
    final payday = r.optDate('payday');
    if (payday != null && incomeSourceId == null) {
      r.fail('payday', 'only pay from a source has a payday');
    }
    final occurredOn = r.date('occurred_on');
    final note = r.optStr('note');
    if (note != null &&
        note.trim().length > TransactionValidator.maxNoteLength) {
      r.fail('note', 'too long');
    }
    return BackupTransaction(
      id: r.id(),
      createdAt: r.timestamp('created_at'),
      updatedAt: r.timestamp('updated_at'),
      type: type,
      amountMinor: amount,
      occurredOn: occurredOn,
      categoryId: categoryId,
      incomeSourceId: incomeSourceId,
      payday: payday,
      accountId: r.optStr('account_id'),
      note: note,
    );
  }
}

/// Typed reads from one row, with the row's place in every error.
class _Row {
  _Row(this.table, this.index, this.map);

  final String table;
  final int index;
  final Map<String, Object?> map;

  String _where(String key) => '$table[$index].$key';

  Never _badField(String key, String expected) =>
      throw _Invalid(BackupProblem.badField, '${_where(key)}: $expected');

  Never fail(String key, String reason) =>
      throw _Invalid(BackupProblem.badValue, '${_where(key)}: $reason');

  T _required<T>(String key, String expected) {
    final value = map[key];
    return value is T ? value : _badField(key, expected);
  }

  T? _optional<T extends Object>(String key, String expected) {
    final value = map[key];
    if (value == null) {
      return null;
    }
    return value is T ? value : _badField(key, expected);
  }

  String str(String key) => _required<String>(key, 'expected text');

  String? optStr(String key) => _optional<String>(key, 'expected text');

  /// JSON numbers with a decimal point decode as `double`, so they fail
  /// here: the file holds whole centavos and basis points only.
  int integer(String key) => _required<int>(key, 'expected a whole number');

  int? optInt(String key) => _optional<int>(key, 'expected a whole number');

  bool boolean(String key) => _required<bool>(key, 'expected true or false');

  String id() {
    final value = str('id');
    if (value.isEmpty) {
      fail('id', 'empty');
    }
    return value;
  }

  DateTime timestamp(String key) {
    final parsed = DateTime.tryParse(str(key));
    if (parsed == null || !parsed.isUtc) {
      fail(key, 'not an ISO-8601 UTC time');
    }
    return parsed;
  }

  /// A `YYYY-MM-DD` day, as text.
  String date(String key) {
    final value = str(key);
    try {
      DateOnly.parseIso(value);
    } on FormatException {
      fail(key, 'not a YYYY-MM-DD date');
    }
    return value;
  }

  String? optDate(String key) => map[key] == null ? null : date(key);

  String periodKey(String key) {
    final value = str(key);
    if (!BackupParser._periodKey.hasMatch(value)) {
      fail(key, 'not a YYYY-MM key');
    }
    return value;
  }

  String? optPeriodKey(String key) => map[key] == null ? null : periodKey(key);

  String oneOf(String key, Set<String> allowed) {
    final value = str(key);
    if (!allowed.contains(value)) {
      fail(key, 'unknown value');
    }
    return value;
  }

  int nonNegative(String key) {
    final value = integer(key);
    if (value < 0) {
      fail(key, 'negative');
    }
    return value;
  }

  int? units(String key) {
    final value = optInt(key);
    if (InputValidators.units(value) != null) {
      fail(key, 'must be 0 to ${InputValidators.maxUnits}');
    }
    return value;
  }

  /// Not empty, and at most [maxLength] characters when it is given.
  String name(String key, {int? maxLength}) {
    final trimmed = str(key).trim();
    if (trimmed.isEmpty) {
      fail(key, 'empty');
    }
    if (maxLength != null && trimmed.length > maxLength) {
      fail(key, 'too long');
    }
    return map[key]! as String;
  }
}
