import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/currencies.dart';
import 'package:trakki/domain/models/app_settings.dart';

void main() {
  test('PHP is first and is the settings default', () {
    expect(Currencies.all.first, Currencies.php);
    expect(Currencies.php.code, AppSettings.defaultCurrencyCode);
    expect(Currencies.php.symbol, '₱');
  });

  test('codes are unique three-letter ISO style codes', () {
    final codes = Currencies.all.map((c) => c.code).toList();
    expect(codes.toSet(), hasLength(codes.length));
    for (final code in codes) {
      expect(code, matches(RegExp(r'^[A-Z]{3}$')));
    }
  });

  test('byCode finds a currency and falls back to PHP', () {
    expect(Currencies.byCode('USD'), Currencies.usd);
    expect(Currencies.byCode('XYZ'), Currencies.php);
  });
}
