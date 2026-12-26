import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/calculators/account_balances.dart';
import 'package:trakki/domain/calculators/payday_schedule.dart';
import 'package:trakki/features/accounts/presentation/providers/account_providers.dart';
import 'package:trakki/features/income/presentation/providers/payday_providers.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:trakki/features/shell/presentation/app_tab.dart';
import 'package:trakki/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:trakki/shared/widgets/display/app_icon.dart';
import 'package:trakki/shared/widgets/navigation/app_scaffold.dart';

import '../../support/app_test_cleanup.dart';

/// The bottom tab bar's height, and that everything in it fits (DESIGN.md
/// section 9).
void main() {
  // Label sizes depend on the real font. Labels use only its w600 weight.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-SemiBold.ttf'));
    await loader.load();
  });

  const phoneHeight = 780.0;
  const lastRow = Key('last row');

  /// The shell on a phone [width] dp wide, with a system navigation area of
  /// [systemBar] dp at the bottom.
  Future<void> pumpShell(
    WidgetTester tester, {
    double width = 360,
    double textScale = 1,
    double systemBar = 24,
  }) async {
    const ratio = 3.0;
    tester.view.devicePixelRatio = ratio;
    tester.view.physicalSize = Size(width, phoneHeight) * ratio;
    final insets = FakeViewPadding(top: 24 * ratio, bottom: systemBar * ratio);
    tester.view.padding = insets;
    tester.view.viewPadding = insets;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // The bar needs no data, so no database is opened.
          currentPeriodReadyProvider.overrideWith((ref) async => '2026-11'),
          allCategoriesProvider.overrideWith((ref) => Stream.value(const [])),
          accountsViewProvider.overrideWithValue(
            const AsyncData(
              AccountsView(
                balances: AccountBalances([]),
                lastUsedId: null,
                formatter: MoneyFormatter(),
              ),
            ),
          ),
          paydayViewProvider.overrideWithValue(
            AsyncData(
              PaydayView(
                schedule: PaydaySchedule(
                  sources: const [],
                  entries: const [],
                  pay: const [],
                  answers: const [],
                  startDay: 1,
                  today: DateTime.utc(2026, 11, 20),
                ),
                accounts: const [],
                corrections: const [],
                formatter: const MoneyFormatter(),
              ),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: AppShell(
            location: AppTab.overview.path,
            child: Builder(
              builder: (context) => ListView(
                padding: EdgeInsets.only(
                  bottom: AppScaffold.contentBottomPadding(context),
                ),
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(
                      key: i == 29 ? lastRow : null,
                      height: AppSpacing.listTileMinHeight,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    unmountOnTearDown(tester);
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 360.0]) {
    for (final textScale in [1.0, 1.3, 2.0]) {
      testWidgets('icons, indicators, and labels fit at ${textScale}x text on '
          'a $width dp phone', (tester) async {
        await pumpShell(tester, width: width, textScale: textScale);
        expect(tester.takeException(), isNull);

        final destinations = find.byType(NavigationDestination);
        expect(destinations, findsNWidgets(AppTab.values.length));
        for (final tab in AppTab.values) {
          final destination = destinations.at(tab.index);
          Finder inTab(Finder matching) =>
              find.descendant(of: destination, matching: matching);

          final box = tester.getRect(destination);
          expect(box.height, AppSpacing.tabBarHeight);
          expect(box.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));

          final indicator = tester.getRect(
            inTab(find.byType(NavigationIndicator)),
          );
          final icon = tester.getRect(inTab(find.byType(AppIcon)));
          final label = tester.getRect(inTab(find.text(tab.label)));

          // Room above the indicator and below the label, and no overlap.
          expect(indicator.top - box.top, greaterThanOrEqualTo(3));
          expect(box.bottom - label.bottom, greaterThanOrEqualTo(3));
          expect(label.top - indicator.bottom, AppSpacing.xs);
          expect(indicator.contains(icon.topLeft), isTrue);
          expect(indicator.contains(icon.bottomRight), isTrue);

          // The whole word on one line, inside its own tab.
          expect(label.left, greaterThan(box.left));
          expect(label.right, lessThan(box.right));
          final text = tester.renderObject<RenderParagraph>(
            inTab(find.text(tab.label)),
          );
          expect(
            text.size.width,
            greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
            reason: '${tab.label} wraps',
          );
          // Flutter grows tab labels up to 1.3x and no further.
          expect(
            text.textScaler.scale(10),
            moreOrLessEquals(10 * textScale.clamp(1, 1.3)),
          );
        }
      });
    }
  }

  testWidgets('a thin line sits on the top edge of the bar', (tester) async {
    await pumpShell(tester);

    final lined = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.position == DecorationPosition.foreground &&
          w.decoration ==
              const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.outline,
                    width: AppStroke.hairline,
                  ),
                ),
              ),
    );
    expect(lined, findsOneWidget);
    expect(tester.getRect(lined), tester.getRect(find.byType(NavigationBar)));
  });

  testWidgets('the active tab is primary with no pill, the others grey', (
    tester,
  ) async {
    await pumpShell(tester);

    for (final tab in AppTab.values) {
      final active = tab == AppTab.overview;
      final color = active ? AppColors.primary : AppColors.textSecondary;
      final destination = find.byType(NavigationDestination).at(tab.index);
      Finder inTab(Finder matching) =>
          find.descendant(of: destination, matching: matching);

      expect(
        tester.widget<Text>(inTab(find.text(tab.label))).style!.color,
        color,
        reason: tab.label,
      );
      final icon = inTab(find.byIcon(active ? tab.activeIcon : tab.icon));
      expect(
        tester
            .widget<RichText>(
              find.descendant(of: icon, matching: find.byType(RichText)),
            )
            .text
            .style!
            .color,
        color,
        reason: tab.label,
      );
      expect(
        tester
            .widget<NavigationIndicator>(
              inTab(find.byType(NavigationIndicator)),
            )
            .color,
        Colors.transparent,
      );
    }
  });

  testWidgets('the Add button is a primary circle with a white plus', (
    tester,
  ) async {
    await pumpShell(tester);
    final button = find.byType(FloatingActionButton);
    expect(tester.getSize(button), const Size.square(AppSpacing.addButtonSize));
    final material = tester.widget<Material>(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );
    expect(material.shape, const CircleBorder());
    expect(material.color, AppColors.primary);
    expect(material.elevation, 0);
    expect(
      tester
          .widget<RichText>(
            find.descendant(of: button, matching: find.byType(RichText)),
          )
          .text
          .style!
          .color,
      AppColors.onPrimary,
    );
  });

  test('nothing in the app has a shadow', () {
    final using = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where(
          (f) => f.readAsStringSync().contains(
            RegExp(r'\bBoxShadow\(|\bboxShadow:'),
          ),
        )
        .map((f) => f.uri.pathSegments.last);
    expect(using, isEmpty);
  });

  for (final (name, systemBar) in [
    ('gesture navigation', 24.0),
    ('3-button navigation', 48.0),
  ]) {
    testWidgets('the bar, Add button, and list end sit right with $name', (
      tester,
    ) async {
      await pumpShell(tester, systemBar: systemBar);

      // The bar's color runs to the screen edge; its tabs stop above the
      // system navigation area.
      final bar = tester.getRect(find.byType(NavigationBar));
      expect(bar.bottom, phoneHeight);
      expect(bar.height, AppSpacing.tabBarHeight + systemBar);
      final tabs = tester.getRect(find.byType(NavigationDestination).first);
      expect(tabs.top, bar.top);
      expect(tabs.bottom, phoneHeight - systemBar);

      final addButton = tester.getRect(find.byType(FloatingActionButton));
      expect(addButton.height, AppSpacing.addButtonSize);
      expect(bar.top - addButton.bottom, AppSpacing.lg);

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      final last = tester.getRect(find.byKey(lastRow));
      expect(addButton.top - last.bottom, AppSpacing.lg);
    });
  }
}
