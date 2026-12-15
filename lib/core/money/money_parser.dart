import 'money.dart';

/// Turns what the user typed into [Money], with integer math only.
abstract final class MoneyParser {
  /// Enough for any personal budget while keeping sums far from int limits.
  static const int maxWholeDigits = 12;

  static final RegExp _pattern = RegExp(r'^(\d+)(?:\.(\d{0,2}))?$');

  /// Accepts `1760`, `1,760`, `1760.5` and `1,760.50`. Returns null for
  /// empty text, negatives, more than two decimals, or anything else.
  static Money? tryParse(String text) {
    final cleaned = text.trim().replaceAll(',', '');
    final match = _pattern.firstMatch(cleaned);
    if (match == null) {
      return null;
    }
    final whole = match.group(1)!;
    if (whole.length > maxWholeDigits) {
      return null;
    }
    final cents = (match.group(2) ?? '').padRight(2, '0');
    return Money(int.parse(whole) * 100 + int.parse(cents));
  }
}
