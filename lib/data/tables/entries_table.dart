import 'package:drift/drift.dart';

import '../../domain/budget_category.dart';
import '../converters/date_only_converter.dart';
import 'months_table.dart';

/// Itemized Savings, Wants and Family Support entries. Amount is centavos.
@DataClassName('EntryRow')
class EntriesTable extends Table {
  @override
  String get tableName => 'entries';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthId =>
      integer().references(MonthsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get category => textEnum<BudgetCategory>()();
  TextColumn get date => text().map(const DateOnlyConverter())();
  TextColumn get note => text()();
  IntColumn get amount => integer()();
}
