import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/category_style_keys.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';

void main() {
  test('every category icon key has an icon', () {
    for (final key in CategoryIconKeys.all) {
      expect(AppIcons.categoryByKey, contains(key), reason: key);
    }
    expect(AppIcons.categoryByKey, hasLength(CategoryIconKeys.all.length));
  });

  test('every account icon key has an icon, and an unknown one a wallet', () {
    expect(AppIcons.accountByKey.keys, AccountIconKeys.all);
    expect(AppIcons.forAccountKey('nope'), AppIcons.wallet);
    expect(AppIcons.forAccountKey(AccountIconKeys.bank), AppIcons.bank);
  });

  test('an unknown key falls back instead of crashing', () {
    expect(AppIcons.forCategoryKey('nope'), AppIcons.dotsThree);
    expect(AppIcons.forCategoryKey(CategoryIconKeys.bus), AppIcons.bus);
  });

  test('icons point at the fonts phosphor_flutter bundles', () {
    expect(AppIcons.piggyBank.fontPackage, 'phosphor_flutter');
    expect(AppIcons.piggyBank.fontFamily, 'PhosphorRegular');
    expect(AppIcons.walletFill.fontFamily, 'PhosphorFill');
    expect(AppIcons.walletFill.codePoint, AppIcons.wallet.codePoint);
  });

  // phosphor_flutter 2.1.0's Dart classes do not compile on Flutter 3.50
  // (they extend IconData, now a final class). One stray import would break
  // every build, so guard against it.
  test('no Dart file imports package:phosphor_flutter', () {
    final offenders = [
      for (final dir in ['lib', 'test'])
        for (final file in Directory(dir).listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              file.readAsStringSync().contains(
                "import 'package:${'phosphor_flutter'}/",
              ))
            file.path,
    ];
    expect(offenders, isEmpty);
  });
}
