import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settingsRepo;
  late MonthRepository monthRepo;
  late EntryRepository entryRepo;

  setUp(() {
    db = testDatabase();
    settingsRepo = SettingsRepository(db);
    monthRepo = MonthRepository(db);
    entryRepo = EntryRepository(db);
  });

  tearDown(() => db.close());

  final defaults = BudgetSettings.defaults();

  Entry entry(BudgetCategory c, int amount, {int? id}) => Entry(
    id: id,
    category: c,
    date: DateTime(2026, 11, 10),
    note: 'Lunch',
    amount: amount,
  );

  group('EntryRepository', () {
    late List<MonthRecord> months;

    setUp(() async {
      await settingsRepo.save(defaults);
      months = await monthRepo.watchAll().first;
    });

    test('adds, groups by month and deletes entries', () async {
      final a = await entryRepo.add(
        months[0].id,
        entry(BudgetCategory.wants, 1000),
      );
      await entryRepo.add(
        months[0].id,
        entry(BudgetCategory.familySupport, 2000),
      );
      await entryRepo.add(months[1].id, entry(BudgetCategory.savings, 3000));

      var byMonth = await entryRepo.watchByMonth().first;
      expect(byMonth[months[0].id], hasLength(2));
      expect(byMonth[months[1].id]!.single.amount, 3000);

      await entryRepo.delete(a);
      byMonth = await entryRepo.watchByMonth().first;
      expect(byMonth[months[0].id], hasLength(1));
    });

    test('rejects negative amounts', () async {
      expect(
        () => entryRepo.add(months[0].id, entry(BudgetCategory.wants, -1)),
        throwsArgumentError,
      );
    });
  });
}
