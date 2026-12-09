import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/converters.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../helpers/test_database.dart';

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

    test('deleting a month also deletes its entries', () async {
      await settingsRepo.save(defaults);
      final m = (await monthRepo.watchAll().first).first;
      await entryRepo.add(m.id, entry(BudgetCategory.savings, 500));
      await monthRepo.delete(m.id);
      expect(await db.select(db.entriesTable).get(), isEmpty);
    });
  });

  group('EntryRepository', () {
    late List<MonthRecord> months;

    setUp(() async {
      await settingsRepo.save(defaults);
      months = await monthRepo.watchAll().first;
    });

    test('adds, groups by month, updates and deletes entries', () async {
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

      await entryRepo.update(
        Entry(
          id: a,
          category: BudgetCategory.wants,
          date: DateTime(2026, 11, 12),
          note: 'Movie',
          amount: 1500,
        ),
      );
      byMonth = await entryRepo.watchByMonth().first;
      final updated = byMonth[months[0].id]!.firstWhere((e) => e.id == a);
      expect(updated.note, 'Movie');
      expect(updated.amount, 1500);
      expect(updated.date, DateTime.utc(2026, 11, 12));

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

    test('update needs an id', () async {
      expect(
        () => entryRepo.update(entry(BudgetCategory.wants, 1)),
        throwsArgumentError,
      );
    });
  });

  group('DateOnlyConverter', () {
    const c = DateOnlyConverter();

    test('round-trips as yyyy-MM-dd with no time zone shift', () {
      expect(c.toSql(DateTime(2027, 5, 3, 23, 30)), '2027-05-03');
      expect(c.fromSql('2027-05-03'), DateTime.utc(2027, 5, 3));
    });
  });
}
