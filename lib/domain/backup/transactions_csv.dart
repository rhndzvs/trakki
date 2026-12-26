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

  static const List<String> header = [
    'Date',
    'Type',
    'Category',
    'Amount',
    'Note',
    // Last, so the columns of spreadsheets already in use never move.
    'Account',
  ];

  /// A spreadsheet runs a cell that starts with one of these as a formula,
  /// so text cells that start with one get a leading `'`. Tab and carriage
  /// return are on the list too (OWASP, CSV injection).
  static const Set<String> _formulaStarts = {'=', '+', '-', '@', '\t', '\r'};

  /// All [transactions], oldest first (by date, then by when they were
  /// logged, then by id so the order is total and never depends on the
  /// input order). [categories] and [accounts] give the names; archived ones
  /// keep theirs.
  static String build(
    List<BackupTransaction> transactions,
    List<BackupCategory> categories,
    List<BackupAccount> accounts,
  ) {
    final names = {for (final c in categories) c.id: c.name};
    final accountNames = {for (final a in accounts) a.id: a.name};
    final sorted = [...transactions]
      ..sort((a, b) {
        final byDate = a.occurredOn.compareTo(b.occurredOn);
        if (byDate != 0) {
          return byDate;
        }
        final byLogged = a.createdAt.compareTo(b.createdAt);
        return byLogged != 0 ? byLogged : a.id.compareTo(b.id);
      });
    final buffer = StringBuffer(bom)
      ..write(header.join(','))
      ..write(lineEnd);
    for (final t in sorted) {
      final category = t.categoryId == null ? '' : names[t.categoryId] ?? '';
      buffer
        ..write(
          [
            // Date, type, and amount are never guarded: they are made by the
            // app, never typed by the user, and a guard would turn a
            // negative amount into text.
            _quote(t.occurredOn),
            _quote(t.type),
            _quote(_guard(category)),
            _quote(MoneyFormatter.plain(Money(t.amountMinor))),
            _quote(_guard(t.note ?? '')),
            _quote(_guard(accountNames[t.accountId] ?? '')),
          ].join(','),
        )
        ..write(lineEnd);
    }
    return buffer.toString();
  }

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
