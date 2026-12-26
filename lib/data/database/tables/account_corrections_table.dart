import 'package:drift/drift.dart';

import 'accounts_table.dart';
import 'base_columns.dart';

/// Each time the user corrected an account's amount. An input, like a
/// transaction, but neither income nor an expense.
@DataClassName('AccountCorrectionRow')
class AccountCorrectionsTable extends Table with BaseColumns {
  @override
  String get tableName => 'account_corrections';

  TextColumn get accountId => text().references(AccountsTable, #id)();

  /// The difference the correction made, up or down. Centavos.
  IntColumn get amountMinor => integer()();

  /// `YYYY-MM-DD` text, like a transaction's date.
  TextColumn get occurredOn => text().withLength(min: 10, max: 10)();

  @override
  List<String> get customConstraints => ['CHECK (amount_minor <> 0)'];
}
