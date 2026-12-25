import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/currencies.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/domain/models/app_settings.dart';

import '../../support/app_fonts.dart';

/// The characters a TrueType font can draw, from its `cmap` table
/// (format 4, which covers every character below U+10000).
Set<int> _charactersIn(File file) {
  final data = ByteData.sublistView(file.readAsBytesSync());
  final tables = data.getUint16(4);
  var cmap = 0;
  for (var i = 0; i < tables; i++) {
    final record = 12 + i * 16;
    if (data.getUint32(record) == 0x636D6170) {
      cmap = data.getUint32(record + 8);
    }
  }
  final found = <int>{};
  for (var i = 0; i < data.getUint16(cmap + 2); i++) {
    final sub = cmap + data.getUint32(cmap + 4 + i * 8 + 4);
    if (data.getUint16(sub) != 4) {
      continue;
    }
    final doubleSegments = data.getUint16(sub + 6);
    final ends = sub + 14;
    final starts = ends + doubleSegments + 2;
    final deltas = starts + doubleSegments;
    final offsets = deltas + doubleSegments;
    for (var s = 0; s < doubleSegments; s += 2) {
      final start = data.getUint16(starts + s);
      final end = data.getUint16(ends + s);
      final offset = data.getUint16(offsets + s);
      for (var c = start; c <= end && c != 0xFFFF; c++) {
        final glyph = offset == 0
            ? (c + data.getUint16(deltas + s)) & 0xFFFF
            : data.getUint16(offsets + s + offset + (c - start) * 2);
        if (glyph != 0) {
          found.add(c);
        }
      }
    }
  }
  return found;
}

void main() {
  test('the 15 currencies, in order, with their names and symbols', () {
    expect(
      [for (final c in Currencies.all) (c.code, c.symbol, c.name)],
      [
        ('PHP', '₱', 'Philippine Peso'),
        ('USD', r'$', 'US Dollar'),
        ('EUR', '€', 'Euro'),
        ('GBP', '£', 'British Pound'),
        ('SGD', r'S$', 'Singapore Dollar'),
        ('AUD', r'A$', 'Australian Dollar'),
        ('CAD', r'C$', 'Canadian Dollar'),
        ('HKD', r'HK$', 'Hong Kong Dollar'),
        ('NZD', r'NZ$', 'New Zealand Dollar'),
        ('AED', 'AED', 'UAE Dirham'),
        ('SAR', 'SAR', 'Saudi Riyal'),
        ('QAR', 'QAR', 'Qatari Riyal'),
        ('CHF', 'CHF', 'Swiss Franc'),
        ('MYR', 'RM', 'Malaysian Ringgit'),
        ('CNY', '¥', 'Chinese Yuan'),
      ],
    );
  });

  test('PHP is the settings default', () {
    expect(Currencies.php.code, AppSettings.defaultCurrencyCode);
  });

  test('codes, symbols, and flags are all unique', () {
    for (final values in [
      Currencies.all.map((c) => c.code),
      Currencies.all.map((c) => c.symbol),
      Currencies.all.map((c) => c.flag),
    ]) {
      expect(values.toSet(), hasLength(Currencies.all.length));
    }
  });

  test('each flag is the one for its code', () {
    // A flag emoji is two "regional indicator" letters. The first two
    // letters of each of these codes are its country, or EU.
    const indicatorA = 0x1F1E6;
    for (final c in Currencies.all) {
      final letters = c.code.codeUnits
          .take(2)
          .map((unit) => indicatorA + unit - 'A'.codeUnitAt(0));
      expect(c.flag.runes, letters, reason: c.code);
    }
  });

  test('a symbol that is the code is written once', () {
    expect(Currencies.php.codeAndSymbol, 'PHP · ₱');
    expect(Currencies.myr.codeAndSymbol, 'MYR · RM');
    for (final c in [
      Currencies.aed,
      Currencies.sar,
      Currencies.qar,
      Currencies.chf,
    ]) {
      expect(c.codeAndSymbol, c.code);
    }
  });

  test('every font weight can draw every symbol', () {
    for (final path in appFontFiles) {
      final characters = _charactersIn(File(path));
      expect(characters, isNot(contains(0x1F1E6)), reason: 'sanity check');
      for (final c in Currencies.all) {
        expect(
          characters,
          containsAll(MoneyFormatter.prefixFor(c.symbol).runes),
          reason: '${c.code} in $path',
        );
      }
    }
  });

  test('byCode finds a currency and falls back to PHP', () {
    expect(Currencies.byCode('USD'), Currencies.usd);
    expect(Currencies.byCode('XYZ'), Currencies.php);
  });
}
