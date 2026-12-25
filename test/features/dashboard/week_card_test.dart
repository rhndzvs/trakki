import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/domain/calculators/week_spending.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/features/dashboard/presentation/widgets/week_card.dart';

import '../../domain/calculators/test_fixtures.dart';
import '../../support/app_fonts.dart';

void main() {
  // Whether the labels and amounts fit depends on the real font.
  setUpAll(loadAppFonts);

  /// The week of Dec 20 - 26, 2026, with today on Wednesday the 23rd.
  Future<void> pump(
    WidgetTester tester,
    List<Transaction> transactions, {
    double width = 360,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 800) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: WeekCard(
              week: WeekSpending.from(
                transactions: transactions,
                categories: [category('wants')],
                today: day(2026, 12, 23),
              ),
              formatter: const MoneyFormatter(),
            ),
          ),
        ),
      ),
    );
  }

  final spending = [
    expense('wants', 25000, day(2026, 12, 21)),
    expense('wants', 40000, day(2026, 12, 23)),
  ];

  BarChartData bars(WidgetTester tester) =>
      tester.widget<BarChart>(find.byType(BarChart)).data;

  /// The days whose amount is showing, as positions in the week.
  List<int> shown(WidgetTester tester) => [
    for (final g in bars(tester).barGroups)
      if (g.showingTooltipIndicators.isNotEmpty) g.x,
  ];

  testWidgets('total, dates, and a label under each of seven bars', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, spending);

    expect(find.text('This week'), findsOneWidget);
    expect(find.text('₱650.00'), findsOneWidget);
    final title = tester.getRect(find.text('This week'));
    final dates = tester.getRect(find.text('Dec 20 - 26'));
    expect(dates.center.dy, closeTo(title.center.dy, 1));
    expect(dates.right, closeTo(360 - 16 - 16, 1.5)); // top right corner

    const names = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final chart = tester.getRect(find.byType(BarChart));
    for (final (i, name) in names.indexed) {
      final label = tester.getRect(find.text(name));
      final number = tester.getRect(find.text('${20 + i}'));
      final center = chart.left + chart.width * (i + 0.5) / 7;
      expect(label.center.dx, closeTo(center, 1));
      expect(number.center.dx, closeTo(center, 1));
      expect(label.top, greaterThan(chart.bottom));
      expect(number.top, greaterThanOrEqualTo(label.bottom));
    }
    expect(find.text('Today'), findsNothing);
    expect(bars(tester).barGroups, hasLength(7));

    // Days still to come are not read out.
    expect(
      find.bySemanticsLabel(
        'Spending by day: Sun Dec 20, 2026 ₱0.00; Mon Dec 21, 2026 ₱250.00; '
        'Tue Dec 22, 2026 ₱0.00; Wed Dec 23, 2026 ₱400.00',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('today is brighter with bold labels; days to come are empty', (
    tester,
  ) async {
    await pump(tester, spending);

    for (final group in bars(tester).barGroups) {
      final rod = group.barRods.single;
      expect(
        rod.color,
        group.x == 3
            ? AppPalette.light.accent
            : AppPalette.light.primarySoft,
      );
      if (group.x > 3) expect(rod.toY, 0);
    }
    FontWeight? weight(String text) =>
        tester.widget<Text>(find.text(text)).style!.fontWeight;
    for (final text in ['Wed', '23']) {
      expect(weight(text), AppTextStyles.bodyStrong.fontWeight);
    }
    for (final text in ['Mon', '21', 'Thu', '24']) {
      expect(weight(text), AppTextStyles.body.fontWeight);
    }
  });

  testWidgets('a tap shows a day\'s amount, a second tap hides it', (
    tester,
  ) async {
    await pump(tester, spending);
    expect(shown(tester), isEmpty);

    Future<void> tapDay(String name) async {
      // The label is part of the column, so it works too.
      await tester.tap(find.text(name), warnIfMissed: false);
      await tester.pump();
    }

    await tapDay('Mon');
    expect(shown(tester), [1]);
    final tooltip = bars(tester).barTouchData.touchTooltipData;
    final group = bars(tester).barGroups[1];
    expect(
      tooltip.getTooltipItem(group, 1, group.barRods.single, 0)!.text,
      '₱250.00',
    );

    await tapDay('Wed');
    expect(shown(tester), [3]);
    // Nothing spent, or still to come: nothing to show.
    await tapDay('Tue');
    await tapDay('Fri');
    expect(shown(tester), [3]);
    await tapDay('Wed');
    expect(shown(tester), isEmpty);

    // Anywhere above a bar counts, not only the bar.
    final chart = tester.getRect(find.byType(BarChart));
    await tester.tapAt(chart.topLeft + Offset(chart.width * 1.5 / 7, 4));
    await tester.pump();
    expect(shown(tester), [1]);
  });

  testWidgets('an empty week shows zero and seven empty bars', (tester) async {
    await pump(tester, []);
    expect(find.text('₱0.00'), findsOneWidget);
    expect(
      bars(tester).barGroups.every((g) => g.barRods.single.toY == 0),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('six figures at 2x text on a 320 dp phone', (tester) async {
    await pump(
      tester,
      [expense('wants', 98765432, day(2026, 12, 21))],
      width: 320,
      textScale: 2,
    );
    await tester.tap(find.text('Mon'), warnIfMissed: false);
    await tester.pump();
    expect(shown(tester), [1]);
    expect(tester.takeException(), isNull);
    for (final name in ['Sun', 'Wed', 'Sat']) {
      final rect = tester.getRect(
        find.ancestor(of: find.text(name), matching: find.byType(FittedBox)),
      );
      expect(rect.left, greaterThanOrEqualTo(32));
      expect(rect.right, lessThanOrEqualTo(320 - 32));
    }
  });
}
