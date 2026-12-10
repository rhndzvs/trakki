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
  static final _monthName = DateFormat('MMMM', 'en_US');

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

  /// `30` → `30%`, `12.5` → `12.5%`, `12.25` → `12.25%`. Percentages allow
  /// up to 2 decimals.
  static String percent(num value) => '${_trimDecimals(value.toDouble(), 2)}%';

  /// A percentage for an input field, without the sign: `30`, `12.5`.
  static String editablePercent(double value) => _trimDecimals(value, 2);

  /// Centavos for an input field, without symbol or separators:
  /// `22000` → `220`, `22050` → `220.50`.
  static String editableAmount(int centavos) {
    final pesos = centavos ~/ 100;
    final cents = centavos.abs() % 100;
    return cents == 0 ? '$pesos' : '$pesos.${cents.toString().padLeft(2, '0')}';
  }

  /// `Nov 3, 2026`. The one date format used everywhere.
  static String date(DateTime date) => _date.format(date);

  /// `Nov`. For chart x-axis labels.
  static String shortMonth(DateTime date) => _shortMonth.format(date);

  /// `November 2026`. For month titles.
  static String monthYear(DateTime date) => _monthYear.format(date);

  /// `November`. For sentences about a month of the internship.
  static String monthName(DateTime date) => _monthName.format(date);

  /// `Nov 3, 2026 – Nov 30, 2026`.
  static String dateRange(DateTime start, DateTime end) =>
      '${date(start)} – ${date(end)}';

  /// One decimal at most, with a trailing `.0` dropped.
  static String _trim(double v) => _trimDecimals(v, 1);

  /// At most [places] decimals, with trailing zeros dropped.
  static String _trimDecimals(double v, int places) {
    var s = v.toStringAsFixed(places);
    if (!s.contains('.')) return s;
    s = s.replaceFirst(RegExp(r'0+$'), '');
    return s.endsWith('.') ? s.substring(0, s.length - 1) : s;
  }
}
