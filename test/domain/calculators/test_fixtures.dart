import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/period_budget.dart';
import 'package:trakki/domain/models/period_income.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/models/transfer.dart';

/// Small builders so each test only states what it cares about.

DateTime day(int y, int m, int d) => DateTime.utc(y, m, d);

/// Nov 3, 2026 to Dec 2, 2026 (start day 3).
final BudgetPeriod nov = BudgetPeriod.fromKey('2026-11', 3);

Category category(
  String id, {
  CategoryKind kind = CategoryKind.spending,
  int sortOrder = 0,
  Money? unitRate,
  bool archived = false,
}) => Category(
  id: id,
  name: id,
  kind: kind,
  iconKey: 'wallet',
  colorKey: 'pink',
  sortOrder: sortOrder,
  archived: archived,
  unitRate: unitRate,
  unitLabel: unitRate == null ? null : 'unit',
);

Allocation percent(String categoryId, int bp, {String periodKey = '2026-11'}) =>
    Allocation(
      id: 'a-$categoryId-$periodKey',
      periodKey: periodKey,
      categoryId: categoryId,
      mode: AllocationMode.percent,
      value: bp,
    );

Allocation fixed(
  String categoryId,
  int minor, {
  String periodKey = '2026-11',
  int? units,
  Money? unitRate,
}) => Allocation(
  id: 'a-$categoryId-$periodKey',
  periodKey: periodKey,
  categoryId: categoryId,
  mode: AllocationMode.fixed,
  value: minor,
  units: units,
  unitRate: unitRate,
);

IncomeSource fixedSource(String id, int minor, {bool archived = false}) =>
    IncomeSource(
      id: id,
      name: id,
      payModel: PayModel.fixed,
      amount: Money(minor),
      archived: archived,
      startsInPeriod: '2026-01',
    );

IncomeSource perDaySource(String id, int rateMinor, {bool archived = false}) =>
    IncomeSource(
      id: id,
      name: id,
      payModel: PayModel.perDay,
      amount: Money(rateMinor),
      archived: archived,
      startsInPeriod: '2026-01',
    );

/// A source's saved pay for one period: [amountMinor] is the fixed amount or
/// the daily rate for that period only.
PeriodIncome incomeRow(
  String sourceId, {
  required int amountMinor,
  int? units,
  String periodKey = '2026-11',
}) => PeriodIncome(
  id: 'pi-$sourceId-$periodKey',
  periodKey: periodKey,
  incomeSourceId: sourceId,
  amount: Money(amountMinor),
  units: units,
);

PeriodBudget budget({
  bool addUnallocated = true,
  String periodKey = '2026-11',
}) => PeriodBudget(
  id: 'b-$periodKey',
  periodKey: periodKey,
  addUnallocatedToSavings: addUnallocated,
);

var _txCount = 0;

Transaction expense(
  String categoryId,
  int minor,
  DateTime on, {
  String? accountId,
}) => Transaction(
  id: 't${_txCount++}',
  type: TransactionType.expense,
  amount: Money(minor),
  occurredOn: on,
  categoryId: categoryId,
  accountId: accountId,
);

Transaction income(int minor, DateTime on, {String? accountId}) => Transaction(
  id: 't${_txCount++}',
  type: TransactionType.income,
  amount: Money(minor),
  occurredOn: on,
  accountId: accountId,
);

Transfer transfer(
  String from,
  String to,
  int minor,
  DateTime on, {
  DateTime? loggedAt,
}) => Transfer(
  id: 'm${_txCount++}',
  fromAccountId: from,
  toAccountId: to,
  amount: Money(minor),
  occurredOn: on,
  loggedAt: loggedAt,
);

Account account(String id, int openingMinor, {bool archived = false}) =>
    Account(
      id: id,
      name: id,
      iconKey: AccountIconKeys.wallet,
      openingAmount: Money(openingMinor),
      archived: archived,
    );

AccountCorrection correction(String accountId, int minor, DateTime on) =>
    AccountCorrection(
      id: 'c${_txCount++}',
      accountId: accountId,
      amount: Money(minor),
      occurredOn: on,
    );
