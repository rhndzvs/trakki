/// Parses user-typed text into domain values. Widgets call these and show
/// the returned error under the field.
library;

enum InputError {
  empty,
  notANumber,
  negative,
  tooManyDecimals,
  outOfRange,

  /// Zero where only a positive value makes sense, such as an entry amount.
  zero,
}

/// Either a parsed value or an error.
class ParseResult<T> {
  const ParseResult.ok(T this.value) : error = null;
  const ParseResult.fail(InputError this.error) : value = null;

  final T? value;
  final InputError? error;

  bool get isOk => error == null;
}

final _decimal = RegExp(r'^-?\d+(\.\d+)?$');

/// Strips the peso sign, thousands separators and spaces.
String _clean(String text) => text.replaceAll(RegExp(r'[₱,\s]'), '');

/// Parses a peso amount such as `1,760.50` or `₱220` into centavos.
ParseResult<int> parseMoney(String text) {
  final t = _clean(text);
  if (t.isEmpty) return const ParseResult.fail(InputError.empty);
  // Checked first, so a lone "-" already says why it is not allowed.
  if (t.startsWith('-')) return const ParseResult.fail(InputError.negative);
  if (!_decimal.hasMatch(t)) {
    return const ParseResult.fail(InputError.notANumber);
  }
  final parts = t.split('.');
  final fraction = parts.length > 1 ? parts[1] : '';
  if (fraction.length > 2) {
    return const ParseResult.fail(InputError.tooManyDecimals);
  }
  final pesos = int.tryParse(parts[0]);
  if (pesos == null) return const ParseResult.fail(InputError.outOfRange);
  return ParseResult.ok(pesos * 100 + int.parse(fraction.padRight(2, '0')));
}

/// Parses a percentage from 0 to 100 with up to 2 decimals. A trailing `%`
/// is allowed.
ParseResult<double> parsePercent(String text) {
  final t = text.trim().replaceAll(RegExp(r'%$'), '').trim();
  if (t.isEmpty) return const ParseResult.fail(InputError.empty);
  if (!_decimal.hasMatch(t)) {
    return const ParseResult.fail(InputError.notANumber);
  }
  if (t.startsWith('-')) return const ParseResult.fail(InputError.negative);
  if (t.contains('.') && t.split('.')[1].length > 2) {
    return const ParseResult.fail(InputError.tooManyDecimals);
  }
  final value = double.parse(t);
  if (value > 100) return const ParseResult.fail(InputError.outOfRange);
  return ParseResult.ok(value);
}

/// Like [parsePercent], but as integer hundredths of a percent, the way
/// percentages are stored: `30` → `3000`, `12.5` → `1250`.
ParseResult<int> parsePercentHundredths(String text) {
  final r = parsePercent(text);
  return r.isOk
      ? ParseResult.ok((r.value! * 100).round())
      : ParseResult.fail(r.error!);
}

/// Parses a whole number of days, from 0 up to [max] when given.
ParseResult<int> parseDays(String text, {int? max}) {
  final t = text.trim();
  if (t.isEmpty) return const ParseResult.fail(InputError.empty);
  if (!_decimal.hasMatch(t)) {
    return const ParseResult.fail(InputError.notANumber);
  }
  if (t.startsWith('-')) return const ParseResult.fail(InputError.negative);
  if (t.contains('.')) {
    return const ParseResult.fail(InputError.tooManyDecimals);
  }
  final value = int.tryParse(t);
  if (value == null || (max != null && value > max)) {
    return const ParseResult.fail(InputError.outOfRange);
  }
  return ParseResult.ok(value);
}

/// Parses an itemized entry amount: like [parseMoney], but it must be more
/// than zero, since an entry of ₱0.00 records nothing.
ParseResult<int> parseEntryAmount(String text) {
  final r = parseMoney(text);
  if (r.isOk && r.value == 0) return const ParseResult.fail(InputError.zero);
  return r;
}
