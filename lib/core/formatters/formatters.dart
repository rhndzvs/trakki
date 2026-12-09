import 'package:intl/intl.dart';

/// Display formatting. Money is stored as integer centavos (see CLAUDE.md),
/// so every money formatter takes centavos.
abstract final class Formatters {
  static final _currency = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 2,
  );
  static final _date = DateFormat('MMM d, y', 'en_US');
  static final _shortMonth = DateFormat('MMM', 'en_US');
  static final _monthYear = DateFormat('MMMM y', 'en_US');

  /// `123456` → `₱1,234.56`. Negative values render as `-₱1,234.56`.
  static String currency(int centavos) => _currency.format(centavos / 100);

  /// Compact peso for chart axes: `₱0`, `₱950`, `₱2k`, `₱1.5k`, `₱1.2M`.
  static String compactPeso(int centavos) {
    final pesos = centavos / 100;
    final sign = pesos < 0 ? '-' : '';
    final abs = pesos.abs();
    if (abs >= 1000000) return '$sign₱${_trim(abs / 1000000)}M';
    if (abs >= 1000) return '$sign₱${_trim(abs / 1000)}k';
    return '$sign₱${abs.round()}';
  }

  /// `30` → `30%`, `12.5` → `12.5%`.
  static String percent(num value) => '${_trim(value.toDouble())}%';

  /// `Nov 3, 2026`. The one date format used everywhere.
  static String date(DateTime date) => _date.format(date);

  /// `Nov`. For chart x-axis labels.
  static String shortMonth(DateTime date) => _shortMonth.format(date);

  /// `November 2026`. For month titles.
  static String monthYear(DateTime date) => _monthYear.format(date);

  /// One decimal at most, with a trailing `.0` dropped.
  static String _trim(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}
