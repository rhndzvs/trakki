import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/backup/transactions_csv.dart';

final DateTime _t = DateTime.utc(2026, 11, 3, 9);

BackupCategory _category(String id, String name, {bool archived = false}) =>
    BackupCategory(
      id: id,
      createdAt: _t,
      updatedAt: _t,
      name: name,
      kind: 'spending',
      iconKey: 'wallet',
      colorKey: 'pink',
      sortOrder: 0,
      archived: archived,
    );

BackupAccount _account(String id, String name, {bool archived = false}) =>
    BackupAccount(
      id: id,
      createdAt: _t,
      updatedAt: _t,
      name: name,
      iconKey: 'wallet',
      openingAmountMinor: 0,
      archived: archived,
    );

BackupTransaction _expense({
  String id = 'tx',
  String date = '2026-11-05',
  int amount = 25000,
  String categoryId = 'wants',
  String? accountId,
  String? note,
  DateTime? createdAt,
}) => BackupTransaction(
  id: id,
  createdAt: createdAt ?? _t,
  updatedAt: _t,
  type: 'expense',
  amountMinor: amount,
  occurredOn: date,
  categoryId: categoryId,
  accountId: accountId,
  note: note,
);

BackupTransaction _income({String date = '2026-11-06', String? accountId}) =>
    BackupTransaction(
      id: 'in',
      createdAt: _t,
      updatedAt: _t,
      type: 'income',
      amountMinor: 100000,
      occurredOn: date,
      accountId: accountId,
    );

final List<BackupCategory> _categories = [
  _category('wants', 'Wants'),
  _category('old', 'Old stuff', archived: true),
];

final List<BackupAccount> _accounts = [
  _account('gcash', 'GCash'),
  _account('closed', 'Old bank', archived: true),
];

BackupTransfer _transfer({
  String id = 'tr',
  String date = '2026-11-05',
  String from = 'gcash',
  String to = 'closed',
  DateTime? createdAt,
}) => BackupTransfer(
  id: id,
  createdAt: createdAt ?? _t,
  updatedAt: _t,
  fromAccountId: from,
  toAccountId: to,
  amountMinor: 50000,
  occurredOn: date,
);

String _build(
  List<BackupTransaction> transactions, {
  List<BackupCategory>? categories,
  List<BackupAccount>? accounts,
  List<BackupTransfer> transfers = const [],
  List<BackupIncomeSource> sources = const [],
}) => TransactionsCsv.build(
  transactions,
  transfers,
  categories ?? _categories,
  accounts ?? _accounts,
  sources,
);

const String _headerLine =
    '\uFEFFDate,Type,Category,Amount,Note,Account,To account,'
    'Income source\r\n';

/// The data lines, without the BOM and header.
List<String> _rows(String csv) {
  final lines = csv.split('\r\n');
  expect(lines.last, '', reason: 'ends with a line break');
  return lines.sublist(1, lines.length - 1);
}

/// The Note column of every line. For notes with no comma.
Iterable<String> _notes(String csv) => _rows(csv).map((r) => r.split(',')[4]);

void main() {
  test('starts with a UTF-8 BOM and the header, lines end in CRLF', () {
    final csv = _build([_expense()]);
    expect(csv, startsWith(_headerLine));
    expect(csv.replaceAll('\r\n', '').contains('\n'), isFalse);
  });

  test('no transactions gives the header row only', () {
    expect(_build([]), _headerLine);
  });

  test('an expense and an income row', () {
    final csv = _build([_expense(note: 'Lunch', amount: 176000), _income()]);
    expect(_rows(csv), [
      '2026-11-05,expense,Wants,1760.00,Lunch,,,',
      // Income has no category: the cell is empty.
      '2026-11-06,income,,1000.00,,,,',
    ]);
  });

  test('received pay names its source, archived ones too', () {
    final csv = _build(
      [
        BackupTransaction(
          id: 'pay',
          createdAt: _t,
          updatedAt: _t,
          type: 'income',
          amountMinor: 680000,
          occurredOn: '2026-11-16',
          accountId: 'gcash',
          incomeSourceId: 'job',
          payday: '2026-11-15',
        ),
      ],
      sources: [
        BackupIncomeSource(
          id: 'job',
          createdAt: _t,
          updatedAt: _t,
          name: '=Salary',
          payModel: 'fixed',
          amountMinor: 700000,
          archived: true,
          startsInPeriod: '2026-11',
        ),
      ],
    );
    expect(_rows(csv), ["2026-11-16,income,,6800.00,,GCash,,'=Salary"]);
  });

  test('a transfer has both accounts, and no category or note', () {
    final csv = _build(
      [
        _expense(id: 'b', note: 'Lunch', accountId: 'gcash'),
        _income(date: '2026-11-04'),
      ],
      transfers: [
        // Same day and same logged time as Lunch, so the id decides.
        _transfer(id: 'a'),
        _transfer(id: 'c'),
        _transfer(id: 'd', date: '2026-11-01', from: 'closed', to: 'gcash'),
      ],
    );
    expect(_rows(csv), [
      '2026-11-01,transfer,,500.00,,Old bank,GCash,',
      '2026-11-04,income,,1000.00,,,,',
      '2026-11-05,transfer,,500.00,,GCash,Old bank,',
      '2026-11-05,expense,Wants,250.00,Lunch,GCash,,',
      '2026-11-05,transfer,,500.00,,GCash,Old bank,',
    ]);
  });

  test('the account keeps its name, archived ones too', () {
    final csv = _build([
      _expense(accountId: 'gcash', note: 'Lunch'),
      _income(accountId: 'closed'),
    ]);
    expect(_rows(csv), [
      '2026-11-05,expense,Wants,250.00,Lunch,GCash,,',
      '2026-11-06,income,,1000.00,,Old bank,,',
    ]);
  });

  test('amounts are plain numbers from centavos', () {
    final csv = _build([
      _expense(id: 'a', amount: 1),
      _expense(id: 'b', amount: 123456789),
    ]);
    expect(_rows(csv).map((r) => r.split(',')[3]), ['0.01', '1234567.89']);
  });

  test('oldest first: by date, then by when it was logged', () {
    final csv = _build([
      _expense(id: 'late', date: '2026-11-09', note: 'c'),
      _expense(
        id: 'second',
        date: '2026-11-01',
        note: 'b',
        createdAt: _t.add(const Duration(hours: 1)),
      ),
      _expense(id: 'first', date: '2026-11-01', note: 'a'),
    ]);
    expect(_notes(csv), ['a', 'b', 'c']);
  });

  test('same date and same logged time: ordered by id, whatever the input '
      'order', () {
    final rows = [
      for (final id in ['c-id', 'a-id', 'd-id', 'b-id'])
        _expense(id: id, note: id),
    ];
    final expected = ['a-id', 'b-id', 'c-id', 'd-id'];
    for (var i = 0; i < rows.length; i++) {
      final input = [...rows.skip(i), ...rows.take(i)];
      expect(_notes(_build(input)), expected, reason: 'rotation $i');
      expect(
        _notes(_build(input.reversed.toList())),
        expected,
        reason: 'rotation $i reversed',
      );
    }
  });

  test('archived categories keep their name', () {
    final csv = _build([_expense(categoryId: 'old')]);
    expect(_rows(csv).single, startsWith('2026-11-05,expense,Old stuff,'));
  });

  test('commas and line breaks are quoted', () {
    final csv = _build([
      _expense(note: 'Rice, eggs'),
      _expense(id: 'b', note: 'line one\nline two'),
    ]);
    expect(csv, contains(',"Rice, eggs",,,\r\n'));
    expect(csv, contains(',"line one\nline two",,,\r\n'));
  });

  test('quotes inside text are doubled', () {
    final csv = _build(
      [_expense(note: 'The "good" one')],
      categories: [_category('wants', 'Mom\'s "fund"')],
    );
    expect(
      _rows(csv).single,
      '2026-11-05,expense,"Mom\'s ""fund""",250.00,"The ""good"" one",,,',
    );
  });

  test('text that a spreadsheet would run as a formula gets a quote', () {
    for (final start in ['=', '+', '-', '@']) {
      final csv = _build(
        [_expense(note: '${start}SUM(A1)', accountId: 'a')],
        categories: [_category('wants', '${start}Cat')],
        accounts: [_account('a', '${start}Acc'), _account('b', '${start}To')],
        transfers: [_transfer(date: '2026-11-06', from: 'a', to: 'b')],
      );
      expect(_rows(csv), [
        "2026-11-05,expense,'${start}Cat,250.00,'${start}SUM(A1),"
            "'${start}Acc,,",
        "2026-11-06,transfer,,500.00,,'${start}Acc,'${start}To,",
      ], reason: start);
    }
  });

  test('the guard also covers a leading tab, and quotes what needs it', () {
    final csv = _build([
      _expense(note: '\tcmd'),
      _expense(id: 'b', note: '=1,2'),
    ]);
    expect(csv, contains(",'\tcmd,,,\r\n"));
    expect(csv, contains(',"\'=1,2",,,\r\n'));
  });

  test('the guard never touches the date or amount columns', () {
    final cells = _rows(_build([_expense(note: 'ok')])).single.split(',');
    expect(cells[0], '2026-11-05');
    expect(cells[3], '250.00');
  });

  test('a minus inside a note is left alone', () {
    final csv = _build([_expense(note: 'Taxi - airport')]);
    expect(_rows(csv).single, endsWith(',Taxi - airport,,,'));
  });
}
