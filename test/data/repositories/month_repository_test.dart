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

  group('MonthRepository', () {
    test('updates one month only', () async {
      await settingsRepo.save(defaults);
      final months = await monthRepo.watchAll().first;
      final updated = months[1].inputs.copyWith(
        dailyRate: () => 60000,
        internshipDays: 18,
        onsiteDays: 9,
        savingsPct: 40,
        wantsPct: 15.5,
        familyPct: 25,
      );
      await monthRepo.updateInputs(months[1].id, updated);
      final after = await monthRepo.watchAll().first;
      expect(after[1].inputs, updated);
      expect(after[0].inputs, months[0].inputs);
    });

    test('rejects negative values and out-of-range percentages', () async {
      await settingsRepo.save(defaults);
      final m = (await monthRepo.watchAll().first).first;
      expect(
        () => monthRepo.updateInputs(m.id, m.inputs.copyWith(onsiteDays: -1)),
        throwsArgumentError,
      );
      expect(
        () => monthRepo.updateInputs(m.id, m.inputs.copyWith(wantsPct: 101)),
        throwsArgumentError,
      );
    });

    // A database rule: removing a month row (as restore and reset do)
    // never leaves its entries behind.
    test('deleting a month also deletes its entries', () async {
      await settingsRepo.save(defaults);
      final m = (await monthRepo.watchAll().first).first;
      await entryRepo.add(m.id, entry(BudgetCategory.savings, 500));
      await (db.delete(db.monthsTable)..where((t) => t.id.equals(m.id))).go();
      expect(await db.select(db.entriesTable).get(), isEmpty);
    });
  });
}
