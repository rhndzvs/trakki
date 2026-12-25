import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/domain/calculators/dashboard_aggregator.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/features/dashboard/presentation/widgets/where_it_went_card.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/app_progress_bar.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../../support/app_fonts.dart';

CategoryTotal _total(
  String name, {
  required int minor,
  required int share,
  String icon = 'house',
  String color = 'teal',
  bool archived = false,
}) => CategoryTotal(
  category: Category(
    id: name,
    name: name,
    kind: CategoryKind.spending,
    iconKey: icon,
    colorKey: color,
    sortOrder: 0,
    archived: archived,
  ),
  actual: Money(minor),
  budget: Money.zero,
  shareBasisPoints: share,
);

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester,
    List<CategoryTotal> totals, {
    double textScale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 288, // a 320 dp phone's content
                child: WhereItWentCard(
                  totals: totals,
                  formatter: const MoneyFormatter(),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  final totals = [
    _total('Needs', minor: 75000, share: 7500),
    _total(
      'Wants',
      minor: 25000,
      share: 2500,
      icon: 'shoppingBag',
      color: 'lilac',
      archived: true,
    ),
  ];

  testWidgets('one row per category: icon, name, amount, and its share', (
    tester,
  ) async {
    await pump(tester, totals);

    expect(find.text('Where it went'), findsOneWidget);
    expect(find.byIcon(AppIcons.house), findsOneWidget);
    expect(find.byIcon(AppIcons.shoppingBag), findsOneWidget);
    expect(find.text('₱750.00'), findsOneWidget);
    expect(find.text('₱250.00'), findsOneWidget);
    final bars = tester.widgetList<AppProgressBar>(find.byType(AppProgressBar));
    expect(bars.map((b) => b.basisPoints), [7500, 2500]);
    expect(bars.map((b) => b.color), [
      CategoryColors.teal,
      CategoryColors.lilac,
    ]);
    // Both tracks run to the row's end, whatever the share.
    for (var i = 0; i < 2; i++) {
      final track = tester.getRect(find.byType(AppProgressBar).at(i));
      final row = tester.getRect(find.byType(WhereItWentRow).at(i));
      expect(track.left, row.left + 32 + 12); // after the icon and its gap
      expect(track.right, row.right);
    }
    // Only the archived one is marked.
    expect(
      find.descendant(
        of: find.widgetWithText(WhereItWentRow, 'Wants'),
        matching: find.text('Archived'),
      ),
      findsOneWidget,
    );
    expect(find.text('Archived'), findsOneWidget);
  });

  testWidgets('each row is one announcement', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, totals);
    expect(
      tester.getSemantics(find.text('Needs')),
      isSemantics(label: 'Needs\n₱750.00', value: '75%'),
    );
    semantics.dispose();
  });

  testWidgets('a long name and a huge amount fit at 2x text', (tester) async {
    await pump(tester, [
      _total(
        'Transportation and other',
        minor: 9999999999,
        share: 10000,
        archived: true,
      ),
    ], textScale: 2);
    expect(tester.takeException(), isNull);
    final row = tester.getRect(find.byType(WhereItWentRow));
    final amount = tester.getRect(find.byType(MoneyText));
    expect(amount.right, moreOrLessEquals(row.right));
  });
}
