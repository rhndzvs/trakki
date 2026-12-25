import 'dart:math' as math;

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_demo_frame.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_page.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';

import '../../data/test_harness.dart';
import '../../support/app_test_cleanup.dart';

const List<String> _titles = [
  'Welcome to Trakki',
  'Plan every peso',
  'Track as you go',
];

/// How each page's description starts.
const List<String> _descriptions = [
  'A simple way to plan',
  'Split your income',
  'Log an expense',
];

/// The intro tour's text sits in the same place on every page, so nothing
/// jumps on a swipe, and its last button matches the setup steps' button.
void main() {
  late AppDatabase db;

  // Line breaks depend on the real font; the stand-in test font is wider.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  setUp(() {
    db = openTestDatabase();
    closeDatabaseOnTearDown(db);
  });

  Future<void> launch(WidgetTester tester, Size size, double scale) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final platform = tester.platformDispatcher;
    platform.textScaleFactorTestValue = scale;
    addTearDown(platform.clearTextScaleFactorTestValue);
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(platform.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 20, 12)),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await settleDatabase(tester);
  }

  for (final size in const [Size(320, 568), Size(360, 780)]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('${size.width.toInt()} x ${size.height.toInt()} at text '
          'scale $scale: same places on all three pages', (tester) async {
        await launch(tester, size, scale);

        final demos = <Rect>[];
        final titleTops = <double>[];
        final descriptionTops = <double>[];
        for (var i = 0; i < _titles.length; i++) {
          if (i > 0) {
            await tester.tap(find.text('Next'));
            await settleDatabase(tester);
          }
          final title = find.text(_titles[i]);
          final description = find.textContaining(_descriptions[i]);
          final titleRect = tester.getRect(title);
          final descriptionRect = tester.getRect(description);
          demos.add(tester.getRect(find.byType(TourDemoFrame)));
          titleTops.add(titleRect.top);
          descriptionTops.add(descriptionRect.top);

          expect(demos.last.bottom, lessThan(titleRect.top));
          expect(titleRect.bottom, lessThan(descriptionRect.top));
          expect(titleRect.center.dx, moreOrLessEquals(size.width / 2));
          for (final rect in [titleRect, descriptionRect]) {
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(size.width));
          }

          // It scrolls by exactly what does not fit, so not at all when
          // everything fits.
          final page = tester.getRect(find.byType(TourPage));
          final position = tester
              .state<ScrollableState>(
                find.descendant(
                  of: find.byType(TourPage),
                  matching: find.byType(Scrollable),
                ),
              )
              .position;
          expect(
            position.maxScrollExtent,
            moreOrLessEquals(
              math.max(0, descriptionRect.bottom - page.bottom),
              epsilon: 0.01,
            ),
            reason: 'page ${i + 1} scrolls only when it must',
          );
          position.jumpTo(position.maxScrollExtent);
          await tester.pump();
          expect(
            tester.getRect(description).bottom,
            lessThanOrEqualTo(page.bottom + 0.01),
            reason: 'the end of page ${i + 1} can be reached',
          );
        }

        for (var i = 1; i < _titles.length; i++) {
          final reason = 'page ${i + 1} against page 1';
          expect(demos[i], rectMoreOrLessEquals(demos[0]), reason: reason);
          expect(
            titleTops[i],
            moreOrLessEquals(titleTops[0]),
            reason: 'title, $reason',
          );
          expect(
            descriptionTops[i],
            moreOrLessEquals(descriptionTops[0]),
            reason: 'description, $reason',
          );
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('${size.width.toInt()} x ${size.height.toInt()} at text '
          'scale $scale: Get started matches Continue', (tester) async {
        await launch(tester, size, scale);

        Finder button(String label) => find.widgetWithText(AppButton, label);
        EdgeInsetsGeometry? padding(String label) => tester
            .widget<TextButton>(find.widgetWithText(TextButton, label))
            .style
            ?.padding
            ?.resolve({});

        for (var i = 1; i < _titles.length; i++) {
          await tester.tap(find.text('Next'));
          await settleDatabase(tester);
        }
        final getStarted = tester.getRect(button('Get started'));
        final getStartedPadding = padding('Get started');
        expect(getStarted.left, AppSpacing.screenPadding);
        expect(getStarted.right, size.width - AppSpacing.screenPadding);
        expect(size.height - getStarted.bottom, AppSpacing.lg);

        // The first setup step: same size and sides. It sits higher there,
        // because Skip is under it.
        await tester.tap(button('Get started'));
        await settleDatabase(tester);
        final first = tester.getRect(button('Continue'));
        expect(getStarted.size, first.size);
        expect(getStarted.left, first.left);
        expect(getStartedPadding, isNotNull);
        expect(getStartedPadding, padding('Continue'));

        // The second one has no Skip: exactly the same place.
        await tester.tap(button('Continue'));
        await settleDatabase(tester);
        expect(find.text('Skip'), findsNothing);
        expect(tester.getRect(button('Continue')), getStarted);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
