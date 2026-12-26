import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import 'backup_document.dart';

/// Builds the transactions CSV (ARCHITECTURE.md, Backup and restore).
/// Export only, never read back.
abstract final class TransactionsCsv {
  /// Lets Excel see UTF-8, so peso signs and accents show correctly.
  static const String bom = '\uFEFF';

  /// RFC 4180 line ending.
  static const String lineEnd = '\r\n';

  /// The Type of a transfer's row.
  static const String transferType = 'transfer';

  static const List<String> header = [
    'Date',
    'Type',
    'Category',
    'Amount',
    'Note',
    // New columns go last, so the columns of spreadsheets already in use
    // never move.
    'Account',
    'To account',
    'Income source',
  ];

  /// A spreadsheet runs a cell that starts with one of these as a formula,
  /// so text cells that start with one get a leading `'`. Tab and carriage
  /// return are on the list too (OWASP, CSV injection).
  static const Set<String> _formulaStarts = {'=', '+', '-', '@', '\t', '\r'};

  /// All [transactions] and [transfers], oldest first (by date, then by when
  /// they were logged, then by id so the order is total and never depends on
  /// the input order). [categories], [accounts], and [sources] give the
  /// names; archived ones keep theirs. Expected pay is never in it.
  static String build(
    List<BackupTransaction> transactions,
    List<BackupTransfer> transfers,
    List<BackupCategory> categories,
    List<BackupAccount> accounts,
    List<BackupIncomeSource> sources,
  ) {
    final sourceNames = {for (final s in sources) s.id: s.name};
    final names = {for (final c in categories) c.id: c.name};
    final accountNames = {for (final a in accounts) a.id: a.name};
    final lines =
        [
          for (final t in transactions)
            (
              date: t.occurredOn,
              row: t as BackupRow,
              cells: _cells(
                date: t.occurredOn,
                type: t.type,
                category: names[t.categoryId],
                amount: t.amountMinor,
                note: t.note,
                account: accountNames[t.accountId],
                source: sourceNames[t.incomeSourceId],
              ),
            ),
          for (final t in transfers)
            (
              date: t.occurredOn,
              row: t as BackupRow,
              cells: _cells(
                date: t.occurredOn,
                type: transferType,
                amount: t.amountMinor,
                account: accountNames[t.fromAccountId],
                toAccount: accountNames[t.toAccountId],
              ),
            ),
        ]..sort((a, b) {
          final byDate = a.date.compareTo(b.date);
          if (byDate != 0) {
            return byDate;
          }
          final byLogged = a.row.createdAt.compareTo(b.row.createdAt);
          return byLogged != 0 ? byLogged : a.row.id.compareTo(b.row.id);
        });
    final buffer = StringBuffer(bom)
      ..write(header.join(','))
      ..write(lineEnd);
    for (final line in lines) {
      buffer
        ..write(line.cells)
        ..write(lineEnd);
    }
    return buffer.toString();
  }

  /// One line, in the order of [header].
  static String _cells({
    required String date,
    required String type,
    required int amount,
    String? category,
    String? note,
    String? account,
    String? toAccount,
    String? source,
  }) => [
    // Date, type, and amount are never guarded: they are made by the app,
    // never typed by the user, and a guard would turn a negative amount into
    // text.
    _quote(date),
    _quote(type),
    _quote(_guard(category ?? '')),
    _quote(MoneyFormatter.plain(Money(amount))),
    _quote(_guard(note ?? '')),
    _quote(_guard(account ?? '')),
    _quote(_guard(toAccount ?? '')),
    _quote(_guard(source ?? '')),
  ].join(',');

  static String _guard(String text) =>
      text.isNotEmpty && _formulaStarts.contains(text[0]) ? "'$text" : text;

  /// Quotes a cell that holds a comma, a quote, or a line break, and
  /// doubles any quote inside it.
  static String _quote(String text) {
    if (text.contains(RegExp('[",\r\n]'))) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }
}
