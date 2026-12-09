import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/backup/backup_codec.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  final snapshot = BackupSnapshot(
    settings: BudgetSettings.defaults().copyWith(
      defaultDailyRate: () => 50000,
      defaultSavingsPct: 30.25,
    ),
    months: [
      BackupMonth(
        year: 2026,
        month: 11,
        inputs: const MonthInputs(
          dailyRate: 50000,
          internshipDays: 20,
          onsiteDays: 8,
          savingsPct: 30,
          wantsPct: 20,
          familyPct: 30,
        ),
        entries: [
          Entry(
            category: BudgetCategory.savings,
            date: DateTime.utc(2026, 11, 5),
            note: 'Bank deposit',
            amount: 300000,
          ),
          Entry(
            category: BudgetCategory.familySupport,
            date: DateTime.utc(2026, 11, 30),
            note: '',
            amount: 250050,
          ),
        ],
      ),
      BackupMonth(
        year: 2026,
        month: 12,
        inputs: const MonthInputs(
          dailyRate: null,
          internshipDays: 23,
          onsiteDays: 0,
          // Over-allocated months can be saved, so they must round-trip.
          savingsPct: 50,
          wantsPct: 30,
          familyPct: 30,
        ),
        entries: const [],
      ),
    ],
  );

  final exportedAt = DateTime.utc(2026, 12, 9, 10);
  Map<String, dynamic> json() =>
      jsonDecode(BackupCodec.encode(snapshot, exportedAt: exportedAt))
          as Map<String, dynamic>;

  BackupProblem problemOf(Object value) {
    try {
      BackupCodec.decode(value is String ? value : jsonEncode(value));
    } on BackupException catch (e) {
      return e.problem;
    }
    fail('Expected a BackupException');
  }

  test('a backup reads back exactly as written', () {
    final back = BackupCodec.decode(
      BackupCodec.encode(snapshot, exportedAt: exportedAt),
    );
    final s = back.settings;
    expect(s.internshipStart, snapshot.settings.internshipStart);
    expect(s.internshipEnd, snapshot.settings.internshipEnd);
    expect(s.defaultDailyRate, 50000);
    expect(s.defaultSavingsPct, 30.25);
    expect(back.months.length, 2);
    expect(back.months[0].inputs, snapshot.months[0].inputs);
    expect(back.months[1].inputs, snapshot.months[1].inputs);
    expect(back.entryCount, 2);
    final e = back.months[0].entries[1];
    expect(e.category, BudgetCategory.familySupport);
    expect(e.date, DateTime.utc(2026, 11, 30));
    expect(e.amount, 250050);
  });

  test('the file names its format and version', () {
    final j = json();
    expect(j['format'], 'trakki-backup');
    expect(j['version'], 1);
    expect(j['exportedAt'], '2026-12-09T10:00:00.000Z');
    expect(j['months'][0]['entries'][0]['date'], '2026-11-05');
  });

  test('months are sorted oldest first even if the file is not', () {
    final j = json();
    j['months'] = (j['months'] as List).reversed.toList();
    final back = BackupCodec.decode(jsonEncode(j));
    expect(back.months.map((m) => m.month), [11, 12]);
  });

  test('rejects files that are not Trakki backups', () {
    expect(problemOf('not json at all'), BackupProblem.notJson);
    expect(problemOf([1, 2]), BackupProblem.notTrakki);
    expect(problemOf({'format': 'other'}), BackupProblem.notTrakki);
    expect(
      () => BackupCodec.decodeBytes([0xff, 0xfe, 0x00]),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.notJson,
        ),
      ),
    );
    expect(
      () => BackupCodec.decodeBytes(List.filled(BackupCodec.maxBytes + 1, 32)),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.tooLarge,
        ),
      ),
    );
  });

  test('a newer version asks the user to update', () {
    expect(problemOf(json()..['version'] = 2), BackupProblem.newerVersion);
  });

  group('rejects impossible values', () {
    void expectInvalid(String why, void Function(Map<String, dynamic> j) edit) {
      final j = json();
      edit(j);
      expect(problemOf(j), BackupProblem.invalidData, reason: why);
    }

    Map<String, dynamic> month(Map<String, dynamic> j, int i) =>
        (j['months'] as List)[i] as Map<String, dynamic>;
    Map<String, dynamic> entry(Map<String, dynamic> j) =>
        (month(j, 0)['entries'] as List)[0] as Map<String, dynamic>;

    test('in settings', () {
      expectInvalid('missing settings', (j) => j.remove('settings'));
      expectInvalid(
        'end before start',
        (j) => j['settings']['internshipEnd'] = '2026-01-01',
      );
      expectInvalid(
        'impossible date',
        (j) => j['settings']['internshipStart'] = '2026-02-30',
      );
      expectInvalid(
        'negative rate',
        (j) => j['settings']['commuteRatePerDay'] = -1,
      );
      expectInvalid(
        'money as a decimal',
        (j) => j['settings']['commuteRatePerDay'] = 220.5,
      );
      expectInvalid(
        'defaults over 100%',
        (j) => j['settings']['defaultWantsPct'] = 50,
      );
      expectInvalid(
        'three decimals',
        (j) => j['settings']['defaultWantsPct'] = 20.125,
      );
    });

    test('in months', () {
      expectInvalid('month 13', (j) => month(j, 0)['month'] = 13);
      expectInvalid('same month twice', (j) => month(j, 1)['month'] = 11);
      expectInvalid(
        'negative onsite days',
        (j) => month(j, 0)['onsiteDays'] = -1,
      );
      expectInvalid(
        'more days than the month has',
        (j) => month(j, 0)['internshipDays'] = 31,
      );
      expectInvalid('percent over 100', (j) => month(j, 0)['wantsPct'] = 101);
      expectInvalid('rate as text', (j) => month(j, 0)['dailyRate'] = '500');
    });

    test('in entries', () {
      expectInvalid('commute entry', (j) => entry(j)['category'] = 'commute');
      expectInvalid('unknown category', (j) => entry(j)['category'] = 'food');
      expectInvalid(
        'date in another month',
        (j) => entry(j)['date'] = '2026-12-01',
      );
      expectInvalid('zero amount', (j) => entry(j)['amount'] = 0);
      expectInvalid('negative amount', (j) => entry(j)['amount'] = -100);
      expectInvalid('note too long', (j) => entry(j)['note'] = 'x' * 81);
      expectInvalid('note missing', (j) => entry(j).remove('note'));
    });
  });
}
