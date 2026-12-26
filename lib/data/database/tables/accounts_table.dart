import 'package:drift/drift.dart';

import 'base_columns.dart';

@DataClassName('AccountRow')
class AccountsTable extends Table with BaseColumns {
  @override
  String get tableName => 'accounts';

  TextColumn get name => text()();

  /// Key into the account icons, never a code point.
  TextColumn get iconKey => text()();

  /// What the user typed when adding the account. Centavos. Never changed
  /// later: a new amount is saved as a correction.
  IntColumn get openingAmountMinor => integer()();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => ['CHECK (opening_amount_minor >= 0)'];
}
