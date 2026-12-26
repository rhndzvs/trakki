import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/account_picker.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';

import '../../../domain/calculators/test_fixtures.dart';
import '../widget_harness.dart';

void main() {
  final accounts = [account('Cash', 0), account('GCash', 0)];

  bool selected(WidgetTester tester, String label) => tester
      .widget<AppChoiceChip>(find.widgetWithText(AppChoiceChip, label))
      .selected;

  testWidgets('shows a chip per account and reports a tap', (tester) async {
    final picked = <String>[];
    await pumpInApp(
      tester,
      AccountPicker(
        label: 'From',
        choices: accounts,
        selectedId: 'GCash',
        onSelected: picked.add,
      ),
    );
    expect(find.text('From'), findsOneWidget);
    expect(find.byIcon(AppIcons.wallet), findsNWidgets(2));
    expect(selected(tester, 'GCash'), isTrue);
    expect(selected(tester, 'Cash'), isFalse);
    expect(find.text(AccountPicker.noneLabel), findsNothing);

    await tester.tap(find.text('Cash'));
    expect(picked, ['Cash']);
  });

  testWidgets('"None" is last, and selected while nothing is', (tester) async {
    var none = 0;
    await pumpInApp(
      tester,
      AccountPicker(
        label: 'Paid from',
        choices: accounts,
        selectedId: null,
        onSelected: (_) {},
        onNone: () => none++,
        message: 'Choose an account.',
      ),
    );
    expect(
      tester
          .widgetList<AppChoiceChip>(find.byType(AppChoiceChip))
          .map((c) => c.label),
      ['Cash', 'GCash', 'None'],
    );
    expect(selected(tester, 'None'), isTrue);
    expect(find.text('Choose an account.'), findsOneWidget);
    await tester.tap(find.text('None'));
    expect(none, 1);
  });

  testWidgets('undecided: not even "None" is selected', (tester) async {
    await pumpInApp(
      tester,
      AccountPicker(
        label: 'Goes to',
        choices: accounts,
        selectedId: null,
        undecided: true,
        onSelected: (_) {},
        onNone: () {},
      ),
    );
    for (final label in ['Cash', 'GCash', 'None']) {
      expect(selected(tester, label), isFalse, reason: label);
    }
  });
}
