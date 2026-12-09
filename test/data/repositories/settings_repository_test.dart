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

  group('SettingsRepository', () {
    test('has no settings before setup', () async {
      expect(await settingsRepo.get(), isNull);
      expect(await settingsRepo.watch().first, isNull);
    });

    test('saves and reads back every field', () async {
      final s = defaults.copyWith(
        defaultDailyRate: () => 50000,
        defaultWantsPct: 12.5,
      );
      await settingsRepo.save(s);
      final read = (await settingsRepo.get())!;
      expect(read.internshipStart, DateTime.utc(2026, 11, 3));
      expect(read.internshipEnd, DateTime.utc(2027, 5, 3));
      expect(read.commuteRatePerDay, 22000);
      expect(read.maxMonthlyCommuteBudget, 176000);
      expect(read.defaultDailyRate, 50000);
      expect(read.defaultSavingsPct, 30);
      expect(read.defaultWantsPct, 12.5);
      expect(read.defaultFamilyPct, 30);
    });

    test('keeps a single settings row when saved twice', () async {
      await settingsRepo.save(defaults);
      await settingsRepo.save(defaults.copyWith(commuteRatePerDay: 25000));
      expect(await db.select(db.settingsTable).get(), hasLength(1));
      expect((await settingsRepo.get())!.commuteRatePerDay, 25000);
    });

    test('creates the 7 default months with weekday counts', () async {
      await settingsRepo.save(defaults.copyWith(defaultDailyRate: () => 50000));
      final months = await monthRepo.watchAll().first;
      expect(months.map((m) => m.key), [
        '2026-11',
        '2026-12',
        '2027-01',
        '2027-02',
        '2027-03',
        '2027-04',
        '2027-05',
      ]);
      expect(months.map((m) => m.inputs.internshipDays), [
        20,
        23,
        21,
        20,
        23,
        22,
        1,
      ]);
      expect(months.first.inputs.dailyRate, 50000);
      expect(months.first.inputs.onsiteDays, 0);
      expect(months.first.inputs.savingsPct, 30);
    });

    test('rejects invalid settings without writing', () async {
      final bad = defaults.copyWith(defaultSavingsPct: 80);
      await expectLater(settingsRepo.save(bad), throwsArgumentError);
      expect(await settingsRepo.get(), isNull);
      expect(await monthRepo.watchAll().first, isEmpty);
    });

    test('changing dates keeps existing months and their edits', () async {
      await settingsRepo.save(defaults);
      final nov = (await monthRepo.watchAll().first).first;
      await monthRepo.updateInputs(nov.id, nov.inputs.copyWith(onsiteDays: 5));
      await entryRepo.add(nov.id, entry(BudgetCategory.wants, 1000));

      // Shorten to Dec–Mar: Nov, Apr and May must survive.
      await settingsRepo.save(
        defaults.copyWith(
          internshipStart: DateTime(2026, 12, 1),
          internshipEnd: DateTime(2027, 3, 31),
        ),
      );
      var months = await monthRepo.watchAll().first;
      expect(months, hasLength(7));
      expect(months.first.inputs.onsiteDays, 5);
      expect((await entryRepo.watchByMonth().first)[nov.id], hasLength(1));

      // Extend to June: only June is added.
      await settingsRepo.save(
        defaults.copyWith(internshipEnd: DateTime(2027, 6, 30)),
      );
      months = await monthRepo.watchAll().first;
      expect(months.map((m) => m.key).last, '2027-06');
      expect(months, hasLength(8));
      expect(months.first.inputs.onsiteDays, 5);
    });
  });
}
