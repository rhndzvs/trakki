import '../../core/money/money.dart';
import '../../core/utils/date_only.dart';
import '../../domain/models/account.dart';
import '../../domain/models/allocation.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/app_theme_mode.dart';
import '../../domain/models/category.dart' as domain;
import '../../domain/models/income_source.dart';
import '../../domain/models/paydays.dart';
import '../../domain/models/period_budget.dart';
import '../../domain/models/period_income.dart';
import '../../domain/models/transaction.dart' as domain;
import '../../domain/models/transfer.dart';
import '../database/app_database.dart';

// Text values stored in the database. Kept here so the domain enums can be
// renamed without changing stored data.

const Map<domain.CategoryKind, String> categoryKindToDb = {
  domain.CategoryKind.spending: 'spending',
  domain.CategoryKind.savings: 'savings',
};

const Map<domain.TransactionType, String> transactionTypeToDb = {
  domain.TransactionType.income: 'income',
  domain.TransactionType.expense: 'expense',
};

const Map<AppThemeMode, String> themeModeToDb = {
  AppThemeMode.system: 'system',
  AppThemeMode.light: 'light',
  AppThemeMode.dark: 'dark',
};

DateTime? _day(String? iso) => iso == null ? null : DateOnly.parseIso(iso);

T _fromDb<T>(Map<T, String> map, String value) => map.entries
    .firstWhere(
      (e) => e.value == value,
      orElse: () => throw FormatException('Unknown stored value', value),
    )
    .key;

extension AppSettingsRowMapper on AppSettingsRow {
  AppSettings toDomain() => AppSettings(
    currencyCode: currencyCode,
    periodStartDay: periodStartDay,
    onboardingDone: onboardingDone,
    profileName: profileName,
    themeMode: _fromDb(themeModeToDb, themeMode),
  );
}

extension CategoryRowMapper on CategoryRow {
  domain.Category toDomain() => domain.Category(
    id: id,
    name: name,
    kind: _fromDb(categoryKindToDb, kind),
    iconKey: iconKey,
    colorKey: colorKey,
    sortOrder: sortOrder,
    archived: archived,
  );
}

extension TransactionRowMapper on TransactionRow {
  domain.Transaction toDomain() => domain.Transaction(
    id: id,
    type: _fromDb(transactionTypeToDb, type),
    amount: Money(amountMinor),
    occurredOn: DateOnly.parseIso(occurredOn),
    categoryId: categoryId,
    incomeSourceId: incomeSourceId,
    payday: _day(payday),
    accountId: accountId,
    note: note,
    loggedAt: createdAt,
  );
}

extension TransferRowMapper on TransferRow {
  Transfer toDomain() => Transfer(
    id: id,
    fromAccountId: fromAccountId,
    toAccountId: toAccountId,
    amount: Money(amountMinor),
    occurredOn: DateOnly.parseIso(occurredOn),
    loggedAt: createdAt,
  );
}

extension AccountRowMapper on AccountRow {
  Account toDomain() => Account(
    id: id,
    name: name,
    iconKey: iconKey,
    openingAmount: Money(openingAmountMinor),
    archived: archived,
    addedOn: DateOnly.of(createdAt.toLocal()),
  );
}

extension AccountCorrectionRowMapper on AccountCorrectionRow {
  AccountCorrection toDomain() => AccountCorrection(
    id: id,
    accountId: accountId,
    amount: Money(amountMinor),
    occurredOn: DateOnly.parseIso(occurredOn),
  );
}

const Map<PayModel, String> payModelToDb = {
  PayModel.fixed: 'fixed',
  PayModel.perDay: 'per_day',
};

const Map<AllocationMode, String> allocationModeToDb = {
  AllocationMode.percent: 'percent',
  AllocationMode.fixed: 'fixed',
};

extension IncomeSourceRowMapper on IncomeSourceRow {
  IncomeSource toDomain() => IncomeSource(
    id: id,
    name: name,
    payModel: _fromDb(payModelToDb, payModel),
    amount: Money(amountMinor),
    archived: archived,
    startsInPeriod: startsInPeriod,
    endsInPeriod: endsInPeriod,
    paydays: Paydays.fromDays(paydayFirst, paydaySecond),
    accountId: accountId,
    paydaysFrom: _day(paydaysFrom),
  );
}

extension PaydayAnswerRowMapper on PaydayAnswerRow {
  PaydayAnswer toDomain() => PaydayAnswer(
    id: id,
    incomeSourceId: incomeSourceId,
    payday: DateOnly.parseIso(payday),
    hiddenOn: _day(hiddenOn),
    skipped: skipped,
  );
}

extension PeriodIncomeRowMapper on PeriodIncomeRow {
  PeriodIncome toDomain() => PeriodIncome(
    id: id,
    periodKey: periodKey,
    incomeSourceId: incomeSourceId,
    amount: Money(amountMinor),
    timesPaid: paydays ?? 1,
    units: units,
  );
}

extension PeriodBudgetRowMapper on PeriodBudgetRow {
  PeriodBudget toDomain() => PeriodBudget(
    id: id,
    periodKey: periodKey,
    addUnallocatedToSavings: addUnallocatedToSavings,
  );
}

extension AllocationRowMapper on AllocationRow {
  Allocation toDomain() => Allocation(
    id: id,
    periodKey: periodKey,
    categoryId: categoryId,
    mode: _fromDb(allocationModeToDb, mode),
    value: value,
  );
}
