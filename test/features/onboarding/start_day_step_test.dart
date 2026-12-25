import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_motion.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/features/onboarding/presentation/widgets/budget_month_preview.dart';
import 'package:trakki/features/onboarding/presentation/widgets/start_day_grid.dart';
import 'package:trakki/features/onboarding/presentation/widgets/start_day_step.dart';

import '../../support/app_fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  /// The step in a scroll view with the screen's side padding, as in setup.
  /// [today] is midday UTC, the same local day in any common time zone.
  Future<void> pumpStep(
    WidgetTester tester, {
    (int, int, int) today = (2026, 12, 25),
    Size size = const Size(360, 780),
    double textScale = 1,
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final platform = tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        disableAnimations: reduceMotion,
      );
    addTearDown(platform.clearTextScaleFactorTestValue);
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    final (year, month, day) = today;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(
            () => DateTime.utc(year, month, day, 12),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: StartDayStep(),
            ),
          ),
        ),
      ),
    );
  }

  Finder dayText(int day) => find.descendant(
    of: find.byType(StartDayGrid),
    matching: find.text('$day'),
  );

  Finder dayCell(int day) =>
      find.ancestor(of: dayText(day), matching: find.byType(InkWell));

  Finder dayCircle(int day) =>
      find.ancestor(of: dayText(day), matching: find.byType(AnimatedContainer));

  Future<void> pick(WidgetTester tester, int day) async {
    await tester.ensureVisible(dayCell(day));
    await tester.pump();
    await tester.tap(dayCell(day));
    await tester.pumpAndSettle();
  }

  /// The texts of the preview, in order: heading, month, day, month, day,
  /// and the "Starts again" line.
  List<String?> preview(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(
        of: find.byType(BudgetMonthPreview),
        matching: find.byType(Text),
      ),
    ))
      text.data,
  ];

  Color? paintedColor(WidgetTester tester, int day) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: dayCircle(day), matching: find.byType(DecoratedBox)),
    );
    return (box.decoration as BoxDecoration).color;
  }

  List<int> selectedDays(WidgetTester tester) => [
    for (var day = 1; day <= 28; day++)
      if (paintedColor(tester, day) == AppColors.primary) day,
  ];

  testWidgets('starts on day 1, and a tap selects only that day', (
    tester,
  ) async {
    await pumpStep(tester);
    expect(dayText(28), findsOneWidget);
    expect(dayText(29), findsNothing);
    expect(selectedDays(tester), [1]);

    for (final day in [28, 15, 1]) {
      await pick(tester, day);
      expect(selectedDays(tester), [day]);
    }
  });

  for (final (today, day, expected) in [
    ((2026, 12, 25), 1, ['Dec', '1', 'Dec', '31', '1st']),
    // Across a year end, from both sides of it.
    ((2026, 12, 25), 15, ['Dec', '15', 'Jan', '14', '15th']),
    ((2027, 1, 5), 15, ['Dec', '15', 'Jan', '14', '15th']),
    // Before the start day, so the period began last month.
    ((2026, 12, 25), 28, ['Nov', '28', 'Dec', '27', '28th']),
    // February, in a normal and a leap year.
    ((2027, 2, 10), 1, ['Feb', '1', 'Feb', '28', '1st']),
    ((2028, 2, 10), 1, ['Feb', '1', 'Feb', '29', '1st']),
    ((2027, 2, 10), 28, ['Jan', '28', 'Feb', '27', '28th']),
    ((2027, 2, 28), 28, ['Feb', '28', 'Mar', '27', '28th']),
  ]) {
    testWidgets('on $today, day $day shows ${expected.join(' ')}', (
      tester,
    ) async {
      await pumpStep(tester, today: today);
      await pick(tester, day);
      final [startMonth, startDay, endMonth, endDay, ordinal] = expected;
      expect(preview(tester), [
        'Your budget month',
        startMonth,
        startDay,
        endMonth,
        endDay,
        'Starts again every $ordinal',
      ]);
    });
  }

  testWidgets('screen readers get each day as a button, and hear the new '
      'period', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpStep(tester);

    for (var day = 1; day <= 28; day++) {
      expect(
        tester.getSemantics(find.bySemanticsLabel('Day $day')),
        isSemantics(
          label: 'Day $day',
          isButton: true,
          hasSelectedState: true,
          isSelected: day == 1,
          hasTapAction: true,
        ),
      );
    }

    // A screen reader's double tap, not a touch.
    final day15 = tester.getSemantics(find.bySemanticsLabel('Day 15'));
    day15.owner!.performAction(day15.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Day 15')),
      isSemantics(isSelected: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Day 1')),
      isSemantics(isSelected: false),
    );
    // The whole label: the arrow and the pages add nothing to it.
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Your budget month: ')),
      ),
      isSemantics(
        label:
            'Your budget month: Dec 15, 2026 to Jan 14, 2027. '
            'Starts again every 15th',
        isLiveRegion: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('the change fades, then stops', (tester) async {
    await pumpStep(tester);
    await tester.tap(dayCell(15));
    await tester.pump();
    await tester.pump(AppMotion.duration ~/ 4);
    expect(paintedColor(tester, 15), isNot(AppColors.primary));
    expect(preview(tester), containsAll(<String>['1', '15']));

    await tester.pumpAndSettle();
    expect(selectedDays(tester), [15]);
    expect(preview(tester), isNot(contains('1')));
  });

  testWidgets('with reduce motion the change is instant', (tester) async {
    await pumpStep(tester, reduceMotion: true);
    await tester.tap(dayCell(15));
    // Two frames with no time between them, so nothing had time to fade.
    // Only the tap's own ripple may still be running.
    await tester.pump();
    await tester.pump();
    expect(selectedDays(tester), [15]);
    expect(preview(tester), [
      'Your budget month',
      ...['Dec', '15', 'Jan', '14'],
      'Starts again every 15th',
    ]);
  });

  for (final (size, scale, cellWidth) in [
    (const Size(320, 568), 1.0, 40.0),
    (const Size(320, 568), 2.0, 40.0),
    (const Size(360, 780), 1.0, 320 / 7),
    (const Size(360, 780), 2.0, 320 / 7),
    (const Size(376, 780), 1.0, 48.0),
  ]) {
    testWidgets('${size.width.toInt()} x ${size.height.toInt()} at ${scale}x '
        'text: days are big enough and nothing is cut off', (tester) async {
      await pumpStep(tester, size: size, textScale: scale);
      // The widest numbers, on the grid and on the first page.
      await pick(tester, 28);

      for (var day = 1; day <= 28; day++) {
        final cell = tester.getRect(dayCell(day));
        expect(cell.width, moreOrLessEquals(cellWidth, epsilon: 0.01));
        expect(cell.height, AppSpacing.minTouchTarget);
        final circle = tester.getRect(dayCircle(day));
        for (final side in [circle.width, circle.height]) {
          expect(
            side,
            moreOrLessEquals(AppCalendarSize.dayCircle, epsilon: 0.01),
          );
        }
        final number = tester.getRect(dayText(day));
        expect(circle.contains(number.topLeft), isTrue, reason: '$day');
        expect(circle.contains(number.bottomRight), isTrue, reason: '$day');
      }

      for (final element
          in find
              .descendant(
                of: find.byType(StartDayStep),
                matching: find.byType(RichText),
              )
              .evaluate()) {
        final paragraph = element.renderObject! as RenderParagraph;
        final text = paragraph.text.toPlainText();
        expect(paragraph.didExceedMaxLines, isFalse, reason: text);
        // No word is broken or wider than its place.
        expect(
          paragraph.getMinIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(paragraph.size.width + 0.01),
          reason: text,
        );
      }
      final last = find.text('Starts again every 28th');
      await tester.ensureVisible(last);
      await tester.pump();
      expect(tester.getRect(last).bottom, lessThanOrEqualTo(size.height));
      expect(tester.takeException(), isNull);
    });
  }
}
