import 'package:intl/intl.dart';

import 'money.dart';

/// Turns [Money] into display text such as `₱1,760.00`. This and `MoneyText`
/// are the only places money becomes a string.
class MoneyFormatter {
  const MoneyFormatter({this.symbol = defaultSymbol});

  /// Philippine peso, the default currency (PHP).
  static const String defaultSymbol = '₱';

  final String symbol;

  // v1 assumes two decimal places (ARCHITECTURE.md section 6).
  static const int _minorPerMajor = 100;

  static final RegExp _endsInLetter = RegExp(r'[A-Za-z]$');

  /// What goes right before the digits: the symbol, plus a space when it
  /// ends in a letter, so `AED 1,760.00` does not run together. The space
  /// never breaks across lines.
  static String prefixFor(String symbol) =>
      _endsInLetter.hasMatch(symbol) ? '$symbol\u00A0' : symbol;

  /// Formats with a currency symbol, thousands separators, and two decimals.
  /// Negative amounts get a leading minus: `-₱320.00`.
  String format(Money money) {
    final sign = money.isNegative ? '-' : '';
    return '$sign${prefixFor(symbol)}${grouped(Money(money.minor.abs()))}';
  }

  /// Thousands separators and two decimals without the symbol: `1,760.00`.
  /// For amount inputs, which show the symbol beside the text.
  static String grouped(Money money) {
    final absMinor = money.minor.abs();
    final whole = absMinor ~/ _minorPerMajor;
    final wholeText = NumberFormat('#,##0', 'en_US').format(whole);
    final cents = (absMinor % _minorPerMajor).toString().padLeft(2, '0');
    return '${money.isNegative ? '-' : ''}$wholeText.$cents';
  }

  /// Like [format], with the direction in the text itself: `+₱1,000.00`
  /// coming in or saved, `-₱250.00` spent. Zero has no sign.
  String formatSigned(Money money) =>
      money.isPositive ? '+${format(money)}' : format(money);

  /// A plain decimal for files such as CSV: `1760.00`, `-12.50`. No symbol
  /// and no thousands separator, so spreadsheets read it as a number.
  /// Integer math only.
  static String plain(Money money) {
    final absMinor = money.minor.abs();
    final whole = absMinor ~/ _minorPerMajor;
    final cents = (absMinor % _minorPerMajor).toString().padLeft(2, '0');
    return '${money.isNegative ? '-' : ''}$whole.$cents';
  }

  /// Short text for chart axes, rounded to whole units: `₱900`, `₱1.5k`,
  /// `₱15k`, `₱1.2M`. Below 10k and 10M it keeps one decimal when it is
  /// not zero. Integer math only. Exact amounts use [format].
  String compact(Money money) {
    final start = '${money.isNegative ? '-' : ''}${prefixFor(symbol)}';
    // Whole units, rounded half up.
    final whole = (money.minor.abs() + _minorPerMajor ~/ 2) ~/ _minorPerMajor;
    if (whole < 1000) {
      return '$start$whole';
    }
    const thousand = 1000;
    const million = 1000000;
    // 999,999 rounds to 1000k, so it is shown as 1M instead.
    final (unit, suffix) = whole < million - thousand ~/ 2
        ? (thousand, 'k')
        : (million, 'M');
    final String text;
    if (whole >= 10 * unit) {
      text = '${(whole + unit ~/ 2) ~/ unit}';
    } else {
      // Tenths of the unit, rounded half up: 1,450 → 15 → "1.5".
      final tenths = (whole * 10 + unit ~/ 2) ~/ unit;
      text = tenths % 10 == 0
          ? '${tenths ~/ 10}'
          : '${tenths ~/ 10}.${tenths % 10}';
    }
    return '$start$text$suffix';
  }
}
