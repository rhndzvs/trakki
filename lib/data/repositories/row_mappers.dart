import '../../core/money/money.dart';
import '../../core/utils/date_only.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/category.dart' as domain;
import '../../domain/models/transaction.dart' as domain;
import '../database/app_database.dart';

// Text values stored in the database. Kept here so the domain enums can be
// renamed without changing stored data.

const Map<domain.CategoryKind, String> categoryKindToDb = {
  domain.CategoryKind.spending: 'spending',
  domain.CategoryKind.savings: 'savings',
  domain.CategoryKind.rateQuantity: 'rate_quantity',
};

const Map<domain.TransactionType, String> transactionTypeToDb = {
  domain.TransactionType.income: 'income',
  domain.TransactionType.expense: 'expense',
};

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
    unitRate: unitRateMinor == null ? null : Money(unitRateMinor!),
    unitLabel: unitLabel,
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
    note: note,
  );
}
