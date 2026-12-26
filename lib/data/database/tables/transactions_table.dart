import 'package:drift/drift.dart';

import 'accounts_table.dart';
import 'base_columns.dart';
import 'categories_table.dart';
import 'income_sources_table.dart';

@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_occurred_on', columns: {#occurredOn})
@TableIndex(
  name: 'transactions_category_occurred_on',
  columns: {#categoryId, #occurredOn},
)
// The same payday can never be received twice.
@TableIndex.sql(
  'CREATE UNIQUE INDEX transactions_source_payday_live '
  'ON transactions (income_source_id, payday) '
  'WHERE deleted_at IS NULL AND payday IS NOT NULL',
)
class TransactionsTable extends Table with BaseColumns {
  @override
  String get tableName => 'transactions';

  /// `income` or `expense`.
  TextColumn get type => text()();

  /// Always positive. [type] gives the direction. Centavos.
  IntColumn get amountMinor => integer()();

  /// Required for expenses, null for income.
  TextColumn get categoryId =>
      text().nullable().references(CategoriesTable, #id)();

  /// Set only on pay received from an income source, so it is never added to
  /// what the source is expected to pay.
  TextColumn get incomeSourceId =>
      text().nullable().references(IncomeSourcesTable, #id)();

  /// `YYYY-MM-DD` text, not a timestamp, so time zones can never move a
  /// transaction to another day. Sorts correctly as a string.
  TextColumn get occurredOn => text().withLength(min: 10, max: 10)();

  TextColumn get note => text().nullable()();

  /// The account an expense is paid from or income goes to. Null means no
  /// account, as for everything logged before accounts existed. Always null
  /// for savings deposits. Added in schema 4, so it stays after the others.
  TextColumn get accountId =>
      text().nullable().references(AccountsTable, #id)();

  /// The payday (`YYYY-MM-DD`) this received pay settles. Null for pay with
  /// no set date and for everything else. Added in schema 7, so it stays the
  /// last column.
  TextColumn get payday => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (amount_minor > 0)'];
}
