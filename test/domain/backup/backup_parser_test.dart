import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/currencies.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/backup/backup_parser.dart';
import 'package:trakki/domain/backup/backup_upgrades.dart';

import 'backup_fixtures.dart';

BackupParseResult _parse(String text) => BackupParser.parse(
  text,
  currentSchemaVersion: AppDatabase.currentSchemaVersion,
  today: _today,
);

final DateTime _today = DateTime.utc(2026, 11, 20);

/// The file as a schema 5 app saved it: Commute cost ₱220 × 8 onsite days
/// in the period of today.
JsonMap _unitCostFile() {
  final file = fullFile()..['schemaVersion'] = 5;
  rowsIn(file, 'categories').first
    ..['unit_rate_minor'] = null
    ..['unit_label'] = null;
  rowsIn(file, 'allocations').first
    ..['units'] = null
    ..['unit_rate_minor'] = null;
  (((file['tables']! as JsonMap)['categories']!) as List).add({
    ...categoryRow(id: 'cat-2', name: 'Commute', kind: 'rate_quantity'),
    'unit_rate_minor': 25000,
    'unit_label': 'onsite day',
  });
  (((file['tables']! as JsonMap)['allocations']!) as List).add({
    ...allocationRow(id: 'al-2', categoryId: 'cat-2'),
    'units': 8,
    'unit_rate_minor': 22000,
  });
  return file;
}

/// Expects [file] to be refused for [problem].
void _refused(JsonMap file, BackupProblem problem) {
  final result = _parse(encode(file));
  expect(
    result,
    isA<BackupInvalid>().having((r) => r.problem, 'problem', problem),
  );
}

/// [file] after [change] is refused for [problem].
void _refusedAfter(void Function(JsonMap file) change, BackupProblem problem) {
  final file = fullFile();
  change(file);
  _refused(file, problem);
}

/// [file] as an app from before paydays would have saved it.
JsonMap _withoutPaydays(JsonMap file) {
  rowsIn(file, 'payday_answers').clear();
  for (final row in rowsIn(file, 'income_sources')) {
    for (final column in [
      'payday_first',
      'payday_second',
      'account_id',
      'paydays_from',
    ]) {
      row[column] = null;
    }
  }
  for (final row in rowsIn(file, 'transactions')) {
    row['payday'] = null;
    row['income_source_id'] = null;
  }
  return file;
}

/// [file] as an app from before accounts would have saved it.
JsonMap _withoutAccounts(JsonMap file) {
  _withoutPaydays(file);
  rowsIn(file, 'accounts').clear();
  rowsIn(file, 'account_corrections').clear();
  rowsIn(file, 'transfers').clear();
  for (final row in rowsIn(file, 'transactions')) {
    row['account_id'] = null;
  }
  return file;
}

void main() {
  group('valid files', () {
    test('a minimal file (settings only) parses', () {
      final result = _parse(encode(minimalFile()));
      expect(result, isA<BackupValid>());
      final doc = (result as BackupValid).document;
      expect(doc.settings.currencyCode, 'PHP');
      expect(doc.settings.periodStartDay, 3);
      expect(doc.transactions, isEmpty);
    });

    test('a full file parses, and writes back to the same JSON', () {
      final file = fullFile();
      final result = _parse(encode(file));
      final doc = (result as BackupValid).document;
      expect(doc.transactions, hasLength(2));
      expect(doc.allocations.single.value, 2000);
      expect(doc.periodIncome.single.units, 20);
      expect(doc.toJson(), file);
    });

    test('ids and timestamps are kept exactly', () {
      final file = fullFile();
      rowsIn(file, 'transactions').first['created_at'] =
          '2026-11-05T01:02:03.456789Z';
      final doc = (_parse(encode(file)) as BackupValid).document;
      final tx = doc.transactions.first;
      expect(tx.id, 'tx-1');
      expect(tx.createdAt, DateTime.utc(2026, 11, 5, 1, 2, 3, 456, 789));
    });

    test('a leading BOM is ignored', () {
      expect(_parse('\uFEFF${encode(fullFile())}'), isA<BackupValid>());
    });

    test('unknown icon and color keys are kept, not refused', () {
      final file = fullFile();
      rowsIn(file, 'categories').first
        ..['icon_key'] = 'rocket'
        ..['color_key'] = 'neon';
      final doc = (_parse(encode(file)) as BackupValid).document;
      expect(doc.categories.single.iconKey, 'rocket');
    });

    test('optional columns may be left out', () {
      final file = fullFile();
      rowsIn(file, 'transactions').first.remove('note');
      expect(_parse(encode(file)), isA<BackupValid>());
    });
  });

  group('file level', () {
    test('over 20 MB is refused before it is read', () {
      final big = 'x' * (BackupFormat.maxBytes + 1);
      expect(
        _parse(big),
        isA<BackupInvalid>().having(
          (r) => r.problem,
          'problem',
          BackupProblem.tooLarge,
        ),
      );
    });

    test('the size counts UTF-8 bytes, not characters', () {
      // Each ₱ is 3 bytes: under the limit in characters, over it in bytes.
      final text = '₱' * (BackupFormat.maxBytes ~/ 3 + 1);
      expect(BackupParser.isTooLarge(text), isTrue);
      expect(BackupParser.isTooLarge(encode(fullFile())), isFalse);
    });

    test('text that is not JSON', () {
      expect(
        (_parse('hello, this is a shopping list') as BackupInvalid).problem,
        BackupProblem.notJson,
      );
    });

    test('JSON that is not an object, or has no or a wrong marker', () {
      for (final text in ['[1, 2]', '{"a": 1}', '{"format": "other-app"}']) {
        expect(
          (_parse(text) as BackupInvalid).problem,
          BackupProblem.notTrakkiBackup,
          reason: text,
        );
      }
    });

    test('a newer schema version asks for an app update', () {
      _refusedAfter(
        (f) => f['schemaVersion'] = AppDatabase.currentSchemaVersion + 1,
        BackupProblem.newerVersion,
      );
    });

    test('a newer format version asks for an app update', () {
      _refusedAfter(
        (f) => f['formatVersion'] = BackupFormat.formatVersion + 1,
        BackupProblem.newerVersion,
      );
    });

    test('version 0 or a missing version', () {
      _refusedAfter(
        (f) => f['schemaVersion'] = 0,
        BackupProblem.unknownVersion,
      );
      _refusedAfter((f) => f.remove('formatVersion'), BackupProblem.badField);
      _refusedAfter((f) => f['schemaVersion'] = 1.5, BackupProblem.badField);
    });

    test('a missing table', () {
      _refusedAfter(
        (f) => (f['tables']! as JsonMap).remove('categories'),
        BackupProblem.missingTable,
      );
      _refusedAfter((f) => f.remove('tables'), BackupProblem.missingTable);
    });

    test('bad header fields', () {
      _refusedAfter(
        (f) => f['exportedAt'] = 'yesterday',
        BackupProblem.badValue,
      );
      _refusedAfter((f) => f['appVersion'] = 3, BackupProblem.badField);
    });
  });

  group('upgrades', () {
    test('every schema version below the current one has a step', () {
      for (var v = 1; v < AppDatabase.currentSchemaVersion; v++) {
        expect(BackupUpgrades.schemaSteps, contains(v), reason: 'schema $v');
      }
      for (var v = 1; v < BackupFormat.formatVersion; v++) {
        expect(BackupUpgrades.formatSteps, contains(v), reason: 'format $v');
      }
    });

    test('an older file runs each step in order, then is checked', () {
      // Pretend the app is on schema 3 and the file on schema 1.
      final file = fullFile()..['schemaVersion'] = 1;
      final seen = <int>[];
      final result = BackupParser.parse(
        encode(file),
        currentSchemaVersion: 3,
        today: _today,
        schemaSteps: {
          1: (raw, today) {
            seen.add(1);
            expect(today, _today);
            return raw;
          },
          2: (raw, _) {
            seen.add(2);
            rowsIn(raw, 'categories').first['name'] = 'Upgraded';
            return raw;
          },
        },
      );
      expect(seen, [1, 2]);
      final doc = (result as BackupValid).document;
      expect(doc.categories.single.name, 'Upgraded');
      expect(doc.schemaVersion, 3);
    });

    test('an older file with no step for its version is refused', () {
      final result = BackupParser.parse(
        encode(fullFile()..['schemaVersion'] = 1),
        currentSchemaVersion: 2,
        today: _today,
        schemaSteps: const {},
      );
      expect((result as BackupInvalid).problem, BackupProblem.unknownVersion);
    });

    test('a schema 1 file gets no profile name, and loses nothing', () {
      final file = fullFile()..['schemaVersion'] = 1;
      rowsIn(file, 'app_settings').first
        ..remove('profile_name')
        ..remove('theme_mode');

      final doc = (_parse(encode(file)) as BackupValid).document;

      expect(doc.schemaVersion, AppDatabase.currentSchemaVersion);
      expect(doc.settings.profileName, isNull);
      final expected = _withoutAccounts(fullFile());
      rowsIn(expected, 'app_settings').first
        ..['profile_name'] = null
        ..['theme_mode'] = 'system';
      expect(doc.toJson(), expected);
    });

    test('a schema 2 file follows the phone, and loses nothing', () {
      final file = fullFile()..['schemaVersion'] = 2;
      rowsIn(file, 'app_settings').first.remove('theme_mode');

      final doc = (_parse(encode(file)) as BackupValid).document;

      expect(doc.schemaVersion, AppDatabase.currentSchemaVersion);
      final expected = _withoutAccounts(fullFile());
      rowsIn(expected, 'app_settings').first['theme_mode'] = 'system';
      expect(doc.toJson(), expected);
    });

    test('a schema 3 file gets no accounts, and loses nothing', () {
      final file = fullFile()..['schemaVersion'] = 3;
      (file['tables']! as JsonMap)
        ..remove('accounts')
        ..remove('account_corrections')
        ..remove('transfers');
      for (final row in rowsIn(file, 'transactions')) {
        row.remove('account_id');
      }

      final doc = (_parse(encode(file)) as BackupValid).document;

      expect(doc.schemaVersion, AppDatabase.currentSchemaVersion);
      expect(doc.toJson(), _withoutAccounts(fullFile()));
    });

    test('a schema 4 file gets no transfers, and loses nothing', () {
      final file = fullFile()..['schemaVersion'] = 4;
      (file['tables']! as JsonMap).remove('transfers');

      final doc = (_parse(encode(file)) as BackupValid).document;

      expect(doc.schemaVersion, AppDatabase.currentSchemaVersion);
      final expected = _withoutPaydays(fullFile());
      rowsIn(expected, 'transfers').clear();
      expect(doc.toJson(), expected);
    });

    test('a schema 6 file gets no paydays, and its income stays one-off', () {
      final file = fullFile()..['schemaVersion'] = 6;
      (file['tables']! as JsonMap).remove('payday_answers');
      for (final column in [
        'payday_first',
        'payday_second',
        'account_id',
        'paydays_from',
      ]) {
        rowsIn(file, 'income_sources').first.remove(column);
      }
      rowsIn(file, 'period_income').first.remove('paydays');
      for (final row in rowsIn(file, 'transactions')) {
        row.remove('payday');
      }

      final doc = (_parse(encode(file)) as BackupValid).document;

      expect(doc.schemaVersion, AppDatabase.currentSchemaVersion);
      expect(doc.toJson(), _withoutPaydays(fullFile()));
    });

    test('a schema 5 file turns unit costs into expenses, and loses '
        'nothing else', () {
      final doc = (_parse(encode(_unitCostFile())) as BackupValid).document;

      expect(doc.schemaVersion, AppDatabase.currentSchemaVersion);
      final expected = _withoutPaydays(fullFile());
      final tables = expected['tables']! as JsonMap;
      (tables['categories']! as List).add(
        categoryRow(id: 'cat-2', name: 'Commute'),
      );
      (tables['allocations']! as List).add(
        allocationRow(id: 'al-2', categoryId: 'cat-2'),
      );
      (tables['transactions']! as List).add({
        ...expenseRow(id: 'al-2', categoryId: 'cat-2'),
        'amount_minor': 176000,
        'occurred_on': '2026-11-03',
        'note': '8 onsite days × 220.00',
        'account_id': null,
      });
      expect(doc.toJson(), expected);
    });

    test('a schema 5 file with no cost gets no expense', () {
      for (final change in <void Function(JsonMap allocation)>[
        (a) => a['units'] = 0,
        (a) => a['units'] = null,
        (a) => a['unit_rate_minor'] = null,
        (a) => a['unit_rate_minor'] = 0,
        (a) => a['period_key'] = '2026-12', // not started yet
        (a) => a['category_id'] = 'cat-1', // never was a unit cost
      ]) {
        final file = _unitCostFile();
        rowsIn(file, 'allocations').first['period_key'] = '2026-10';
        change(rowsIn(file, 'allocations').last);
        final doc = (_parse(encode(file)) as BackupValid).document;
        expect(doc.transactions, hasLength(2));
        expect(doc.allocations, hasLength(2));
        expect(doc.categories.map((c) => c.kind).toSet(), {'spending'});
      }
    });

    test('a schema 5 file with a broken unit value is refused', () {
      for (final change in <void Function(JsonMap file)>[
        (f) => rowsIn(f, 'allocations').last['unit_rate_minor'] = -1,
        (f) => rowsIn(f, 'allocations').last['units'] = -1,
        (f) => rowsIn(f, 'allocations').last['units'] = 32,
        (f) => rowsIn(f, 'allocations').last['units'] = 2.5,
        (f) => rowsIn(f, 'categories').last['unit_rate_minor'] = -1,
        (f) => rowsIn(f, 'categories').last['unit_label'] = 'x' * 21,
        (f) => rowsIn(f, 'categories').last['unit_label'] = 4,
      ]) {
        final file = _unitCostFile();
        change(file);
        _refused(file, BackupProblem.badValue);
      }
    });

    test('a broken schema 5 file is refused by the usual checks', () {
      final noTable = _unitCostFile();
      (noTable['tables']! as JsonMap).remove('transactions');
      _refused(noTable, BackupProblem.missingTable);

      final noRow = _unitCostFile();
      noRow['tables'] = <String, Object?>{
        ...noRow['tables']! as JsonMap,
        'categories': ['not a row'],
      };
      _refused(noRow, BackupProblem.badField);
    });

    test('a current file with the old kind is refused', () {
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['kind'] = 'rate_quantity',
        BackupProblem.badValue,
      );
    });

    test('a broken schema 1 file is still refused, not a crash', () {
      _refusedAfter(
        (f) => f
          ..['schemaVersion'] = 1
          ..remove('tables'),
        BackupProblem.missingTable,
      );
      _refusedAfter((f) {
        f['schemaVersion'] = 1;
        f['tables'] = <String, Object?>{
          ...f['tables']! as JsonMap,
          'app_settings': ['not a row'],
        };
      }, BackupProblem.badField);
    });
  });

  group('paydays', () {
    void refusedWith(
      String table,
      Map<String, Object?> change,
      BackupProblem problem,
    ) => _refusedAfter((f) => rowsIn(f, table).last.addAll(change), problem);

    test('days, counts, and dates that cannot be', () {
      for (final (table, change) in <(String, Map<String, Object?>)>[
        ('income_sources', {'payday_first': 0}),
        ('income_sources', {'payday_first': 32, 'payday_second': null}),
        ('income_sources', {'payday_first': 30, 'payday_second': 15}),
        ('income_sources', {'payday_first': 28, 'payday_second': 30}),
        ('income_sources', {'payday_first': null}),
        ('income_sources', {'paydays_from': null}),
        ('income_sources', {'paydays_from': '2026-02-30'}),
        ('period_income', {'paydays': 0}),
        ('period_income', {'paydays': 3}),
        ('transactions', {'payday': '2026-13-01'}),
        // Only pay from a source has a payday.
        ('transactions', {'income_source_id': null}),
        ('payday_answers', {'payday': 'soon'}),
        ('payday_answers', {'hidden_on': '2026-11-31'}),
      ]) {
        final file = fullFile();
        rowsIn(file, table).last.addAll(change);
        expect(_parse(encode(file)), isA<BackupInvalid>(), reason: '$change');
      }
    });

    test('links to nothing', () {
      refusedWith('income_sources', {
        'account_id': 'nope',
      }, BackupProblem.missingReference);
      refusedWith('payday_answers', {
        'income_source_id': 'nope',
      }, BackupProblem.missingReference);
    });

    test('one payday received twice, or answered twice', () {
      _refusedAfter(
        (f) => ((f['tables']! as JsonMap)['transactions']! as List).add(
          incomeRow(id: 'tx-3'),
        ),
        BackupProblem.duplicateLiveKey,
      );
      _refusedAfter(
        (f) => ((f['tables']! as JsonMap)['payday_answers']! as List).add(
          answerRow(id: 'pa-2'),
        ),
        BackupProblem.duplicateLiveKey,
      );
    });

    test('pay with no set date can be received any number of times', () {
      final file = fullFile();
      for (final id in ['tx-3', 'tx-4']) {
        ((file['tables']! as JsonMap)['transactions']! as List).add(
          incomeRow(id: id)..['payday'] = null,
        );
      }
      expect(_parse(encode(file)), isA<BackupValid>());
    });
  });

  group('rows', () {
    test('a missing required field', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first.remove('amount_minor'),
        BackupProblem.badField,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first.remove('id'),
        BackupProblem.badField,
      );
    });

    test('a field with the wrong type', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['amount_minor'] = '250',
        BackupProblem.badField,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['archived'] = 'no',
        BackupProblem.badField,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').add(<String, Object?>{}),
        BackupProblem.badField,
      );
    });

    test('no decimals: a money value with a decimal point is refused', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['amount_minor'] = 250.5,
        BackupProblem.badField,
      );
    });

    test('unknown enum values', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['type'] = 'transfer',
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['kind'] = 'debt',
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'income_sources').first['pay_model'] = 'hourly',
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'allocations').first['mode'] = 'ratio',
        BackupProblem.badValue,
      );
    });

    test('duplicate ids within a table', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').last['id'] = 'tx-1',
        BackupProblem.duplicateId,
      );
    });

    test('the same id in two different tables is fine', () {
      final file = fullFile();
      rowsIn(file, 'period_budgets').first['id'] = 'tx-1';
      expect(_parse(encode(file)), isA<BackupValid>());
    });

    test('two live rows for one unique key', () {
      _refusedAfter(
        (f) => rowsIn(f, 'allocations').add(allocationRow(id: 'al-2')),
        BackupProblem.duplicateLiveKey,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'period_budgets').add(budgetRow(id: 'pb-2')),
        BackupProblem.duplicateLiveKey,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'period_income').add(periodIncomeRow(id: 'pi-2')),
        BackupProblem.duplicateLiveKey,
      );
    });

    test('a reference to a row the file does not have', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['category_id'] = 'gone',
        BackupProblem.missingReference,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'allocations').first['category_id'] = 'gone',
        BackupProblem.missingReference,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'period_income').first['income_source_id'] = 'gone',
        BackupProblem.missingReference,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').last['income_source_id'] = 'gone',
        BackupProblem.missingReference,
      );
    });

    test('negative amounts where the database forbids them', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['amount_minor'] = -100,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['amount_minor'] = 0,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'period_income').first['amount_minor'] = -1,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'income_sources').first['amount_minor'] = -1,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'allocations').first
          ..['mode'] = 'fixed'
          ..['value'] = -1,
        BackupProblem.badValue,
      );
    });

    test('accounts and corrections the app could not have saved', () {
      for (final (table, column, value, problem) in [
        ('accounts', 'name', ' ', BackupProblem.badValue),
        ('accounts', 'name', 'x' * 31, BackupProblem.badValue),
        ('accounts', 'opening_amount_minor', -1, BackupProblem.badValue),
        ('account_corrections', 'amount_minor', 0, BackupProblem.badValue),
        (
          'account_corrections',
          'occurred_on',
          '2026-13-01',
          BackupProblem.badValue,
        ),
        (
          'account_corrections',
          'account_id',
          'gone',
          BackupProblem.missingReference,
        ),
        ('transactions', 'account_id', 'gone', BackupProblem.missingReference),
      ]) {
        _refusedAfter((f) => rowsIn(f, table).first[column] = value, problem);
      }
    });

    test('transfers the app could not have saved', () {
      for (final (column, value, problem) in [
        ('amount_minor', 0, BackupProblem.badValue),
        ('amount_minor', -1, BackupProblem.badValue),
        ('occurred_on', '2026-02-30', BackupProblem.badValue),
        ('from_account_id', 'gone', BackupProblem.missingReference),
        ('to_account_id', 'gone', BackupProblem.missingReference),
        // The From account.
        ('to_account_id', 'ac-1', BackupProblem.badValue),
        ('to_account_id', null, BackupProblem.badField),
      ]) {
        _refusedAfter(
          (f) => rowsIn(f, 'transfers').first[column] = value,
          problem,
        );
      }
      _refusedAfter(
        (f) => rowsIn(f, 'transfers').add(transferRow()),
        BackupProblem.duplicateId,
      );
    });

    test('a savings deposit in an account', () {
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['kind'] = 'savings',
        BackupProblem.badValue,
      );
      final without = fullFile();
      rowsIn(without, 'categories').first['kind'] = 'savings';
      rowsIn(without, 'transactions').first['account_id'] = null;
      expect(_parse(encode(without)), isA<BackupValid>());
    });

    test('percent allocations are 0 to 10000 basis points', () {
      for (final ok in [0, 10000]) {
        final file = fullFile();
        rowsIn(file, 'allocations').first['value'] = ok;
        expect(_parse(encode(file)), isA<BackupValid>(), reason: '$ok');
      }
      _refusedAfter(
        (f) => rowsIn(f, 'allocations').first['value'] = 10001,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'allocations').first['value'] = -1,
        BackupProblem.badValue,
      );
    });

    test('workdays are 0 to 31', () {
      for (final bad in [32, -1]) {
        _refusedAfter(
          (f) => rowsIn(f, 'period_income').first['units'] = bad,
          BackupProblem.badValue,
        );
      }
      final file = fullFile();
      rowsIn(file, 'period_income').first['units'] = 31;
      expect(_parse(encode(file)), isA<BackupValid>());
    });

    test('period keys look like YYYY-MM', () {
      for (final bad in ['2026-13', '2026-1', '26-11', '2026-11-01']) {
        _refusedAfter(
          (f) => rowsIn(f, 'allocations').first['period_key'] = bad,
          BackupProblem.badValue,
        );
      }
      _refusedAfter(
        (f) => rowsIn(f, 'income_sources').first['ends_in_period'] = 'soon',
        BackupProblem.badValue,
      );
    });

    test('a source cannot end before it starts', () {
      _refusedAfter(
        (f) => rowsIn(f, 'income_sources').first['ends_in_period'] = '2026-10',
        BackupProblem.badValue,
      );
    });

    test('dates are real YYYY-MM-DD days', () {
      for (final bad in ['2026-02-30', '2026-11-5', 'Nov 5, 2026']) {
        _refusedAfter(
          (f) => rowsIn(f, 'transactions').first['occurred_on'] = bad,
          BackupProblem.badValue,
        );
      }
    });

    test('timestamps are ISO-8601 UTC', () {
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['created_at'] = '2026-11-03',
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['updated_at'] = 'later',
        BackupProblem.badValue,
      );
    });

    test('an expense needs a category and income has none', () {
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['category_id'] = null,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').last['category_id'] = 'cat-1',
        BackupProblem.badValue,
      );
    });

    test('names and notes keep the app limits', () {
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['name'] = 'x' * 31,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'categories').first['name'] = '   ',
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'transactions').first['note'] = 'x' * 201,
        BackupProblem.badValue,
      );
      final file = fullFile();
      rowsIn(file, 'categories').first['name'] = 'x' * 30;
      rowsIn(file, 'transactions').first['note'] = 'x' * 200;
      expect(_parse(encode(file)), isA<BackupValid>());
    });

    test('a long income name is shortened, but an empty one is refused', () {
      for (final length in [30, 31, 200]) {
        final file = fullFile();
        rowsIn(file, 'income_sources').first['name'] = 'x' * length;
        final result = _parse(encode(file));
        expect(result, isA<BackupValid>(), reason: '$length');
        final sources = (result as BackupValid).document.incomeSources;
        expect(sources.first.name, 'x' * 30, reason: '$length');
      }
      _refusedAfter(
        (f) => rowsIn(f, 'income_sources').first['name'] = '   ',
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'income_sources').first['name'] = 7,
        BackupProblem.badField,
      );
    });
  });

  group('settings', () {
    test('the settings row must exist', () {
      _refusedAfter(
        (f) => rowsIn(f, 'app_settings').clear(),
        BackupProblem.settingsMissing,
      );
    });

    test('only one settings row', () {
      _refusedAfter(
        (f) => rowsIn(f, 'app_settings').add(settingsRow(id: 'settings-2')),
        BackupProblem.badValue,
      );
    });

    test('a known currency', () {
      _refusedAfter(
        (f) => rowsIn(f, 'app_settings').first['currency_code'] = 'XYZ',
        BackupProblem.badValue,
      );
      for (final currency in Currencies.all) {
        final file = fullFile();
        rowsIn(file, 'app_settings').first['currency_code'] = currency.code;
        expect(_parse(encode(file)), isA<BackupValid>(), reason: currency.code);
      }
    });

    // 30, not the 15 a user can type: older names must still restore.
    test('a profile name is optional, and at most 30 characters', () {
      final file = fullFile();
      for (final (name, saved) in [
        (null, null),
        ('  ', null),
        ('x' * 30, 'x' * 30),
      ]) {
        rowsIn(file, 'app_settings').first['profile_name'] = name;
        final doc = (_parse(encode(file)) as BackupValid).document;
        expect(doc.settings.profileName, saved);
      }
      _refusedAfter(
        (f) => rowsIn(f, 'app_settings').first['profile_name'] = 'x' * 31,
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'app_settings').first['profile_name'] = 7,
        BackupProblem.badField,
      );
    });

    test('an appearance is required, and one the app knows', () {
      for (final mode in ['system', 'light', 'dark']) {
        final file = fullFile();
        rowsIn(file, 'app_settings').first['theme_mode'] = mode;
        final doc = (_parse(encode(file)) as BackupValid).document;
        expect(doc.settings.themeMode, mode);
      }
      _refusedAfter(
        (f) => rowsIn(f, 'app_settings').first['theme_mode'] = 'pink',
        BackupProblem.badValue,
      );
      _refusedAfter(
        (f) => rowsIn(f, 'app_settings').first.remove('theme_mode'),
        BackupProblem.badField,
      );
    });

    test('a start day from 1 to 28', () {
      for (final bad in [0, 29]) {
        _refusedAfter(
          (f) => rowsIn(f, 'app_settings').first['period_start_day'] = bad,
          BackupProblem.badValue,
        );
      }
    });
  });

  test('every refusal says where, for logs', () {
    final file = fullFile();
    rowsIn(file, 'transactions').first['category_id'] = 'gone';
    final result = _parse(encode(file)) as BackupInvalid;
    expect(result.detail, contains('transactions[0]'));
  });
}
