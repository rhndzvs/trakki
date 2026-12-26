import 'package:drift/drift.dart';

import 'accounts_table.dart';
import 'base_columns.dart';

/// Money moved between two accounts. Kept apart from transactions, so it can
/// never count as income, an expense, or savings. Added in schema 5.
@DataClassName('TransferRow')
class TransfersTable extends Table with BaseColumns {
  @override
  String get tableName => 'transfers';

  @ReferenceName('transfersOut')
  TextColumn get fromAccountId => text().references(AccountsTable, #id)();

  @ReferenceName('transfersIn')
  TextColumn get toAccountId => text().references(AccountsTable, #id)();

  /// Always positive. Centavos.
  IntColumn get amountMinor => integer()();

  /// `YYYY-MM-DD` text, like a transaction's date.
  TextColumn get occurredOn => text().withLength(min: 10, max: 10)();

  @override
  List<String> get customConstraints => [
    'CHECK (amount_minor > 0)',
    'CHECK (from_account_id <> to_account_id)',
  ];
}
