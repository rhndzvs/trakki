import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/currencies.dart';
import 'package:trakki/shared/widgets/cards/currency_tile.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('flag on the left, name over code and symbol, check mark on '
      'the right', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      CurrencyTile(
        currency: Currencies.php,
        selected: true,
        onTap: () => taps++,
      ),
    );

    final flag = tester.getRect(find.text('🇵🇭'));
    final name = tester.getRect(find.text('Philippine Peso'));
    final code = tester.getRect(find.text('PHP · ₱'));
    final check = tester.getRect(find.byIcon(AppIcons.checkCircleFill));
    expect(flag.right, lessThan(name.left));
    expect(code.left, name.left);
    expect(code.top, greaterThanOrEqualTo(name.bottom));
    expect(check.left, greaterThan(name.right));

    await tester.tap(find.text('Philippine Peso'));
    expect(taps, 1);
  });

  testWidgets('screen readers hear the name and code, not the flag or symbol', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final selected in [true, false]) {
      await pumpInApp(
        tester,
        CurrencyTile(
          currency: Currencies.aud,
          selected: selected,
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.byType(CurrencyTile)),
        isSemantics(
          label: 'Australian Dollar\nAUD',
          isSelected: selected,
          isButton: true,
        ),
      );
    }
    handle.dispose();
  });
}
