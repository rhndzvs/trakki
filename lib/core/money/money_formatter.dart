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

  /// Formats with a currency symbol, thousands separators, and two decimals.
  /// Negative amounts get a leading minus: `-₱320.00`.
  String format(Money money) {
    final absMinor = money.minor.abs();
    final whole = absMinor ~/ _minorPerMajor;
    final cents = absMinor % _minorPerMajor;

    final wholeText = NumberFormat('#,##0', 'en_US').format(whole);
    final centsText = cents.toString().padLeft(2, '0');
    final sign = money.isNegative ? '-' : '';

    return '$sign$symbol$wholeText.$centsText';
  }

  /// Like [format], with the direction in the text itself: `+₱1,000.00`
  /// coming in, `-₱250.00` going out. Zero has no sign.
  String formatSigned(Money money) =>
      money.isPositive ? '+${format(money)}' : format(money);
}
