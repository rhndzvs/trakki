import 'package:drift/drift.dart';

import 'base_columns.dart';
import 'categories_table.dart';
import 'income_sources_table.dart';

@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_occurred_on', columns: {#occurredOn})
@TableIndex(
  name: 'transactions_category_occurred_on',
  columns: {#categoryId, #occurredOn},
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

  TextColumn get incomeSourceId =>
      text().nullable().references(IncomeSourcesTable, #id)();

  /// `YYYY-MM-DD` text, not a timestamp, so time zones can never move a
  /// transaction to another day. Sorts correctly as a string.
  TextColumn get occurredOn => text().withLength(min: 10, max: 10)();

  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (amount_minor > 0)'];
}
