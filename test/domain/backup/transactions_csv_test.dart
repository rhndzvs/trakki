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

BackupTransaction _expense({
  String id = 'tx',
  String date = '2026-11-05',
  int amount = 25000,
  String categoryId = 'wants',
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
  note: note,
);

BackupTransaction _income({String date = '2026-11-06', String? note}) =>
    BackupTransaction(
      id: 'in',
      createdAt: _t,
      updatedAt: _t,
      type: 'income',
      amountMinor: 100000,
      occurredOn: date,
      note: note,
    );

final List<BackupCategory> _categories = [
  _category('wants', 'Wants'),
  _category('old', 'Old stuff', archived: true),
];

/// The data lines, without the BOM and header.
List<String> _rows(String csv) {
  final lines = csv.split('\r\n');
  expect(lines.last, '', reason: 'ends with a line break');
  return lines.sublist(1, lines.length - 1);
}

void main() {
  test('starts with a UTF-8 BOM and the header, lines end in CRLF', () {
    final csv = TransactionsCsv.build([_expense()], _categories);
    expect(csv.startsWith('\uFEFFDate,Type,Category,Amount,Note\r\n'), isTrue);
    expect(csv.replaceAll('\r\n', '').contains('\n'), isFalse);
  });

  test('no transactions gives the header row only', () {
    expect(
      TransactionsCsv.build([], _categories),
      '\uFEFFDate,Type,Category,Amount,Note\r\n',
    );
  });

  test('an expense and an income row', () {
    final csv = TransactionsCsv.build([
      _expense(note: 'Lunch', amount: 176000),
      _income(),
    ], _categories);
    expect(_rows(csv), [
      '2026-11-05,expense,Wants,1760.00,Lunch',
      // Income has no category: the cell is empty.
      '2026-11-06,income,,1000.00,',
    ]);
  });

  test('amounts are plain numbers from centavos', () {
    final csv = TransactionsCsv.build([
      _expense(id: 'a', amount: 1),
      _expense(id: 'b', amount: 123456789),
    ], _categories);
    expect(_rows(csv).map((r) => r.split(',')[3]), ['0.01', '1234567.89']);
  });

  test('oldest first: by date, then by when it was logged', () {
    final csv = TransactionsCsv.build([
      _expense(id: 'late', date: '2026-11-09', note: 'c'),
      _expense(
        id: 'second',
        date: '2026-11-01',
        note: 'b',
        createdAt: _t.add(const Duration(hours: 1)),
      ),
      _expense(id: 'first', date: '2026-11-01', note: 'a'),
    ], _categories);
    expect(_rows(csv).map((r) => r.split(',').last), ['a', 'b', 'c']);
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
      final notes = _rows(
        TransactionsCsv.build(input, _categories),
      ).map((r) => r.split(',').last);
      expect(notes, expected, reason: 'rotation $i');
      expect(
        _rows(TransactionsCsv.build(input.reversed.toList(), _categories))
            .map((r) => r.split(',').last),
        expected,
        reason: 'rotation $i reversed',
      );
    }
  });

  test('archived categories keep their name', () {
    final csv = TransactionsCsv.build([
      _expense(categoryId: 'old'),
    ], _categories);
    expect(_rows(csv).single, startsWith('2026-11-05,expense,Old stuff,'));
  });

  test('commas and line breaks are quoted', () {
    final csv = TransactionsCsv.build([
      _expense(note: 'Rice, eggs'),
      _expense(id: 'b', note: 'line one\nline two'),
    ], _categories);
    expect(csv, contains(',"Rice, eggs"\r\n'));
    expect(csv, contains(',"line one\nline two"\r\n'));
  });

  test('quotes inside text are doubled', () {
    final csv = TransactionsCsv.build(
      [_expense(note: 'The "good" one')],
      [_category('wants', 'Mom\'s "fund"')],
    );
    expect(
      _rows(csv).single,
      '2026-11-05,expense,"Mom\'s ""fund""",250.00,"The ""good"" one"',
    );
  });

  test('text that a spreadsheet would run as a formula gets a quote', () {
    for (final start in ['=', '+', '-', '@']) {
      final csv = TransactionsCsv.build(
        [_expense(note: '${start}SUM(A1)')],
        [_category('wants', '${start}Cat')],
      );
      expect(
        _rows(csv).single,
        "2026-11-05,expense,'${start}Cat,250.00,'${start}SUM(A1)",
        reason: start,
      );
    }
  });

  test('the guard also covers a leading tab, and quotes what needs it', () {
    final csv = TransactionsCsv.build([
      _expense(note: '\tcmd'),
      _expense(id: 'b', note: '=1,2'),
    ], _categories);
    expect(csv, contains(",'\tcmd\r\n"));
    expect(csv, contains(',"\'=1,2"\r\n'));
  });

  test('the guard never touches the date or amount columns', () {
    final csv = TransactionsCsv.build([_expense(note: 'ok')], _categories);
    final cells = _rows(csv).single.split(',');
    expect(cells[0], '2026-11-05');
    expect(cells[3], '250.00');
  });

  test('a minus inside a note is left alone', () {
    final csv = TransactionsCsv.build([
      _expense(note: 'Taxi - airport'),
    ], _categories);
    expect(_rows(csv).single, endsWith(',Taxi - airport'));
  });
}
