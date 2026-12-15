import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/features/budget/presentation/screens/budget_screen.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:trakki/shared/widgets/display/category_tile.dart';

import '../../support/app_test_cleanup.dart';
import 'budget_test_harness.dart';

void main() {
  late BudgetHarness h;

  // Tests normally draw text with a stand-in font where every letter is a
  // full square, much wider than the real one. These tests measure line
  // breaks, so they load the bundled Plus Jakarta Sans to match the phone.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  setUp(() => h = BudgetHarness());

  /// A phone [width] dp wide (360 is common). [tall] builds the whole
  /// Budget list at once, so typing in a field never scrolls the summary
  /// card away.
  void usePhone(
    WidgetTester tester, {
    double width = 360,
    double textScale = 1,
    bool tall = true,
  }) {
    tester.view.physicalSize = Size(width * 3, tall ? 9000 : 2400);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  RenderParagraph paragraph(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(find.text(text).first);

  /// Fully shown: not cut off by a line limit and never ellipsized.
  void expectNotCutOff(WidgetTester tester, String text) {
    final widget = tester.widget<Text>(find.text(text).first);
    expect(widget.overflow, isNot(TextOverflow.ellipsis), reason: text);
    expect(paragraph(tester, text).didExceedMaxLines, isFalse, reason: text);
  }

  /// Number of lines the text is laid out on: one selection box per line.
  int lineCount(WidgetTester tester, String text) => paragraph(tester, text)
      .getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      )
      .map((box) => box.top)
      .toSet()
      .length;

  const summaryLabels = [
    'Total income',
    'Total allocated',
    'Add leftover to savings',
    'Leftover money is added to your savings target.',
  ];

  testWidgets('summary labels are not cut off at the default text size', (
    tester,
  ) async {
    usePhone(tester);
    await h.onboard(tester);
    await h.open(tester);
    await h.type(tester, 'Workdays', '20');

    for (final label in summaryLabels) {
      expectNotCutOff(tester, label);
    }
    expect(lineCount(tester, 'Total allocated'), 1);
    // The amounts line up on the right edge of the card.
    final income = tester.getRect(find.text('₱14,000.00').first);
    final allocated = tester.getRect(find.text('₱12,960.00').first);
    expect(income.right, allocated.right);
    await h.close(tester);
  });

  testWidgets('at 1.3x text size the labels wrap instead of being cut off', (
    tester,
  ) async {
    // A small 320 dp phone, where "Total allocated" no longer fits on one
    // line beside ₱12,960.00 at this size, so it has to wrap.
    usePhone(tester, width: 320, textScale: 1.3);
    await h.onboard(tester);
    await h.open(tester);
    await h.type(tester, 'Workdays', '20');

    for (final label in summaryLabels) {
      expectNotCutOff(tester, label);
    }
    expect(lineCount(tester, 'Total allocated'), greaterThan(1));
    expect(tester.takeException(), isNull);
    await h.close(tester);
  });

  testWidgets('the last category scrolls fully clear of the Add button', (
    tester,
  ) async {
    // A normal phone height (800 dp), so the list is longer than the screen.
    usePhone(tester, tall: false);
    await h.onboard(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const AppShell(location: '/budget', child: BudgetScreen()),
        ),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);

    // Scroll to the very end. The list builds items as it scrolls, so its
    // end can move further out after each jump; repeat until it stops.
    final position = tester
        .state<ScrollableState>(
          // The list's own scroll area; text fields inside have their own.
          find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    expect(position.maxScrollExtent, greaterThan(0));
    for (var i = 0; i < 10 && position.pixels < position.maxScrollExtent; i++) {
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
    }
    expect(position.pixels, position.maxScrollExtent);

    final lastTile = tester.getRect(find.byType(CategoryTile).last);
    final addButton = tester.getRect(find.byType(FloatingActionButton));
    final tabBar = tester.getRect(find.byType(NavigationBar));
    expect(
      tester.widget<Text>(
        find.descendant(
          of: find.byType(CategoryTile).last,
          matching: find.text('Family Support'),
        ),
      ),
      isNotNull,
    );
    expect(lastTile.bottom, lessThanOrEqualTo(addButton.top));
    expect(lastTile.bottom, lessThan(tabBar.top));
    await h.close(tester);
  });
}
