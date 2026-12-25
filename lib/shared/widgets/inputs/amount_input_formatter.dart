import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Adds thousands commas while an amount is typed. Works on the text only,
/// never on numbers.
///
/// The cursor keeps the same digits to its right, so it never jumps when a
/// comma comes or goes.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter();

  /// Digits and commas, then at most one dot and two decimals. Anything
  /// else is refused as it is typed.
  static final RegExp _allowed = RegExp(r'^[\d,]*(\.\d{0,2})?$');
  static final RegExp _groupStart = RegExp(r'(?<=\d)(?=(\d{3})+$)');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!_allowed.hasMatch(newValue.text)) {
      return oldValue;
    }
    var text = newValue.text;
    var cursor = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : text.length;

    // Deleting a comma deletes the digit next to it. Otherwise the comma
    // would come straight back, and the key would seem to do nothing.
    if (_deletedOneComma(oldValue, text)) {
      final backspace = oldValue.selection.extentOffset > cursor;
      final digit = backspace ? cursor - 1 : cursor;
      if (digit >= 0 && digit < text.length) {
        text = text.replaceRange(digit, digit + 1, '');
        cursor = backspace ? digit : cursor;
      }
    }

    final right = _withoutCommas(text.substring(cursor)).length;
    final formatted = _group(_withoutCommas(text));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: _offset(formatted, right)),
    );
  }

  static bool _deletedOneComma(TextEditingValue old, String text) =>
      old.selection.isValid &&
      old.selection.isCollapsed &&
      old.text.length - text.length == 1 &&
      _withoutCommas(old.text) == _withoutCommas(text);

  static String _withoutCommas(String text) => text.replaceAll(',', '');

  /// Leading zeros stay: taking the 1 out of 1,000 to type a 2 must leave
  /// the other digits alone.
  static String _group(String text) {
    final dot = text.indexOf('.');
    final whole = dot < 0 ? text : text.substring(0, dot);
    final rest = dot < 0 ? '' : text.substring(dot);
    // ".5" is not an amount to `MoneyParser`, but it is clear what it means.
    final start = whole.isEmpty && dot == 0 ? '0' : whole;
    return '${start.replaceAll(_groupStart, ',')}$rest';
  }

  /// The place in [text] with [right] characters after it, commas not
  /// counted.
  static int _offset(String text, int right) {
    var offset = text.length;
    var left = math.min(right, _withoutCommas(text).length);
    while (left > 0) {
      offset--;
      if (text[offset] != ',') {
        left--;
      }
    }
    return offset;
  }
}
