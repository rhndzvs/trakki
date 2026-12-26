/// The backup file as plain Dart objects (ARCHITECTURE.md, Backup and
/// restore).
///
/// Every row keeps its id and timestamps exactly, so a restored record is
/// the same record. Values are stored the way the database stores them:
/// money in centavos and percents in basis points, always `int`, and enum
/// columns as their database text (`per_day`, `spending`). Soft-deleted
/// rows are never in a backup, so there is no `deleted_at`.
library;

typedef JsonMap = Map<String, Object?>;

/// The values the file's header fields take.
abstract final class BackupFormat {
  static const String marker = 'trakki-backup';

  /// The file layout version this app writes. Older layouts are upgraded by
  /// `BackupUpgrades.formatSteps`.
  static const int formatVersion = 1;

  /// Over this the file is refused before it is read.
  static const int maxBytes = 20 * 1024 * 1024;

  static const String jsonMimeType = 'application/json';
  static const String csvMimeType = 'text/csv';
}

/// Table names, as in the database and the file.
abstract final class BackupTables {
  static const String settings = 'app_settings';
  static const String incomeSources = 'income_sources';
  static const String periodIncome = 'period_income';
  static const String categories = 'categories';
  static const String periodBudgets = 'period_budgets';
  static const String allocations = 'allocations';
  static const String accounts = 'accounts';
  static const String accountCorrections = 'account_corrections';
  static const String transactions = 'transactions';
  static const String transfers = 'transfers';
  static const String paydayAnswers = 'payday_answers';

  /// Parents before children: the order rows are inserted in.
  static const List<String> all = [
    settings,
    accounts,
    incomeSources,
    periodIncome,
    categories,
    periodBudgets,
    allocations,
    accountCorrections,
    transactions,
    transfers,
    paydayAnswers,
  ];
}

/// The database text of each enum column.
abstract final class BackupValues {
  static const Set<String> payModels = {'fixed', 'per_day'};
  static const Set<String> categoryKinds = {spending, savings};
  static const Set<String> allocationModes = {'percent', 'fixed'};
  static const Set<String> transactionTypes = {'income', 'expense'};
  static const Set<String> themeModes = {'system', 'light', 'dark'};

  static const String spending = 'spending';
  static const String savings = 'savings';
  static const String percent = 'percent';
  static const String income = 'income';
  static const String expense = 'expense';
}

/// The columns every row has.
abstract class BackupRow {
  const BackupRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// UTC.
  final DateTime createdAt;

  /// UTC.
  final DateTime updatedAt;

  JsonMap get _columns;

  JsonMap toJson() => {
    'id': id,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    ..._columns,
  };
}

class BackupSettings extends BackupRow {
  const BackupSettings({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.currencyCode,
    required this.periodStartDay,
    required this.onboardingDone,
    required this.themeMode,
    this.profileName,
  });

  final String currencyCode;
  final int periodStartDay;
  final bool onboardingDone;
  final String? profileName;
  final String themeMode;

  @override
  JsonMap get _columns => {
    'currency_code': currencyCode,
    'period_start_day': periodStartDay,
    'onboarding_done': onboardingDone,
    'profile_name': profileName,
    'theme_mode': themeMode,
  };
}

class BackupIncomeSource extends BackupRow {
  const BackupIncomeSource({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.name,
    required this.payModel,
    required this.amountMinor,
    required this.archived,
    required this.startsInPeriod,
    this.endsInPeriod,
    this.paydayFirst,
    this.paydaySecond,
    this.accountId,
    this.paydaysFrom,
  });

  final String name;

  /// `fixed` or `per_day`.
  final String payModel;
  final int amountMinor;
  final bool archived;
  final String startsInPeriod;
  final String? endsInPeriod;
  final int? paydayFirst;
  final int? paydaySecond;
  final String? accountId;

  /// `YYYY-MM-DD`.
  final String? paydaysFrom;

  @override
  JsonMap get _columns => {
    'name': name,
    'pay_model': payModel,
    'amount_minor': amountMinor,
    'archived': archived,
    'starts_in_period': startsInPeriod,
    'ends_in_period': endsInPeriod,
    'payday_first': paydayFirst,
    'payday_second': paydaySecond,
    'account_id': accountId,
    'paydays_from': paydaysFrom,
  };
}

class BackupPeriodIncome extends BackupRow {
  const BackupPeriodIncome({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.periodKey,
    required this.incomeSourceId,
    required this.amountMinor,
    this.units,
    this.paydays,
  });

  final String periodKey;
  final String incomeSourceId;
  final int amountMinor;
  final int? units;

  /// How many times the amount is paid. Null means once.
  final int? paydays;

  @override
  JsonMap get _columns => {
    'period_key': periodKey,
    'income_source_id': incomeSourceId,
    'amount_minor': amountMinor,
    'units': units,
    'paydays': paydays,
  };
}

class BackupCategory extends BackupRow {
  const BackupCategory({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorKey,
    required this.sortOrder,
    required this.archived,
  });

  final String name;

  /// `spending` or `savings`.
  final String kind;
  final String iconKey;
  final String colorKey;
  final int sortOrder;
  final bool archived;

  @override
  JsonMap get _columns => {
    'name': name,
    'kind': kind,
    'icon_key': iconKey,
    'color_key': colorKey,
    'sort_order': sortOrder,
    'archived': archived,
  };
}

class BackupPeriodBudget extends BackupRow {
  const BackupPeriodBudget({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.periodKey,
    required this.addUnallocatedToSavings,
  });

  final String periodKey;
  final bool addUnallocatedToSavings;

  @override
  JsonMap get _columns => {
    'period_key': periodKey,
    'add_unallocated_to_savings': addUnallocatedToSavings,
  };
}

class BackupAllocation extends BackupRow {
  const BackupAllocation({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.periodKey,
    required this.categoryId,
    required this.mode,
    required this.value,
  });

  final String periodKey;
  final String categoryId;

  /// `percent` or `fixed`.
  final String mode;

  /// Basis points for `percent`, centavos for `fixed`.
  final int value;

  @override
  JsonMap get _columns => {
    'period_key': periodKey,
    'category_id': categoryId,
    'mode': mode,
    'value': value,
  };
}

class BackupAccount extends BackupRow {
  const BackupAccount({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.name,
    required this.iconKey,
    required this.openingAmountMinor,
    required this.archived,
  });

  final String name;
  final String iconKey;
  final int openingAmountMinor;
  final bool archived;

  @override
  JsonMap get _columns => {
    'name': name,
    'icon_key': iconKey,
    'opening_amount_minor': openingAmountMinor,
    'archived': archived,
  };
}

class BackupAccountCorrection extends BackupRow {
  const BackupAccountCorrection({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.accountId,
    required this.amountMinor,
    required this.occurredOn,
  });

  final String accountId;

  /// Up or down, never zero.
  final int amountMinor;

  /// `YYYY-MM-DD`.
  final String occurredOn;

  @override
  JsonMap get _columns => {
    'account_id': accountId,
    'amount_minor': amountMinor,
    'occurred_on': occurredOn,
  };
}

class BackupTransaction extends BackupRow {
  const BackupTransaction({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.type,
    required this.amountMinor,
    required this.occurredOn,
    this.categoryId,
    this.incomeSourceId,
    this.payday,
    this.accountId,
    this.note,
  });

  /// `income` or `expense`.
  final String type;
  final int amountMinor;

  /// `YYYY-MM-DD`.
  final String occurredOn;
  final String? categoryId;
  final String? incomeSourceId;

  /// `YYYY-MM-DD`. Only on received pay.
  final String? payday;
  final String? accountId;
  final String? note;

  @override
  JsonMap get _columns => {
    'type': type,
    'amount_minor': amountMinor,
    'category_id': categoryId,
    'income_source_id': incomeSourceId,
    'occurred_on': occurredOn,
    'note': note,
    'account_id': accountId,
    'payday': payday,
  };
}

class BackupPaydayAnswer extends BackupRow {
  const BackupPaydayAnswer({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.incomeSourceId,
    required this.payday,
    required this.skipped,
    this.hiddenOn,
  });

  final String incomeSourceId;

  /// `YYYY-MM-DD`.
  final String payday;

  /// `YYYY-MM-DD`.
  final String? hiddenOn;
  final bool skipped;

  @override
  JsonMap get _columns => {
    'income_source_id': incomeSourceId,
    'payday': payday,
    'hidden_on': hiddenOn,
    'skipped': skipped,
  };
}

class BackupTransfer extends BackupRow {
  const BackupTransfer({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amountMinor,
    required this.occurredOn,
  });

  final String fromAccountId;
  final String toAccountId;
  final int amountMinor;

  /// `YYYY-MM-DD`.
  final String occurredOn;

  @override
  JsonMap get _columns => {
    'from_account_id': fromAccountId,
    'to_account_id': toAccountId,
    'amount_minor': amountMinor,
    'occurred_on': occurredOn,
  };
}

/// A whole backup: header plus the live rows of every table.
class BackupDocument {
  const BackupDocument({
    required this.formatVersion,
    required this.schemaVersion,
    required this.appVersion,
    required this.exportedAt,
    required this.settings,
    required this.incomeSources,
    required this.periodIncome,
    required this.categories,
    required this.periodBudgets,
    required this.allocations,
    required this.accounts,
    required this.accountCorrections,
    required this.transactions,
    required this.transfers,
    required this.paydayAnswers,
  });

  final int formatVersion;

  /// The database schema version the file was made with.
  final int schemaVersion;
  final String appVersion;

  /// UTC.
  final DateTime exportedAt;

  /// Exactly one row.
  final BackupSettings settings;
  final List<BackupIncomeSource> incomeSources;
  final List<BackupPeriodIncome> periodIncome;
  final List<BackupCategory> categories;
  final List<BackupPeriodBudget> periodBudgets;
  final List<BackupAllocation> allocations;
  final List<BackupAccount> accounts;
  final List<BackupAccountCorrection> accountCorrections;
  final List<BackupTransaction> transactions;
  final List<BackupTransfer> transfers;
  final List<BackupPaydayAnswer> paydayAnswers;

  JsonMap toJson() => {
    'format': BackupFormat.marker,
    'formatVersion': formatVersion,
    'schemaVersion': schemaVersion,
    'appVersion': appVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'tables': {
      BackupTables.settings: [settings.toJson()],
      BackupTables.incomeSources: [for (final r in incomeSources) r.toJson()],
      BackupTables.periodIncome: [for (final r in periodIncome) r.toJson()],
      BackupTables.categories: [for (final r in categories) r.toJson()],
      BackupTables.periodBudgets: [for (final r in periodBudgets) r.toJson()],
      BackupTables.allocations: [for (final r in allocations) r.toJson()],
      BackupTables.accounts: [for (final r in accounts) r.toJson()],
      BackupTables.accountCorrections: [
        for (final r in accountCorrections) r.toJson(),
      ],
      BackupTables.transactions: [for (final r in transactions) r.toJson()],
      BackupTables.transfers: [for (final r in transfers) r.toJson()],
      BackupTables.paydayAnswers: [for (final r in paydayAnswers) r.toJson()],
    },
  };
}
