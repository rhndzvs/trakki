import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/app/theme/app_system_bars.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/app_theme_mode.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/dashboard/presentation/screens/profile_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/week_card.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide_images.dart';
import 'package:trakki/shared/widgets/charts/app_bar_chart.dart';
import 'package:trakki/shared/widgets/charts/app_line_chart.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';

import '../domain/backup/backup_fixtures.dart';
import '../features/budget/budget_test_harness.dart';
import '../support/app_test_cleanup.dart';
import '../support/fake_backup_file_service.dart';
import '../support/open_settings.dart';

/// Colors that only the light theme uses. White is one of them as a fill:
/// in the dark theme it is only for text and icons on pink.
const List<Color> _lightFills = [
  AppColors.surface0,
  AppColors.surface1,
  AppColors.surface2,
  AppColors.outline,
  AppColors.primaryContainer,
  AppColors.successContainer,
  AppColors.warningContainer,
  AppColors.dangerContainer,
  AppColors.textPrimary,
];

const List<Color> _lightTexts = [
  AppColors.textPrimary,
  AppColors.textSecondary,
  AppColors.textDisabled,
  // On dark surfaces, pink text is `accent`.
  AppColors.primary,
  AppColors.onPrimaryContainer,
  AppColors.success,
  AppColors.warning,
  AppColors.danger,
];

/// Every light color on screen, with the widget that has it.
List<String> _lightLeftovers(WidgetTester tester) {
  final found = <String>[];
  void fill(Widget widget, Color? color) {
    if (_lightFills.contains(color)) found.add('$widget is filled with $color');
  }

  // White with pink text in both themes, like the card it is on. Home stays
  // loaded, offstage, behind a screen opened from it.
  final pill = tester
      .widgetList(
        find.descendant(
          of: find.byType(BalancePill, skipOffstage: false),
          matching: find.byWidgetPredicate((_) => true, skipOffstage: false),
          skipOffstage: false,
        ),
      )
      .toSet();
  for (final widget in tester.allWidgets) {
    if (pill.contains(widget)) continue;
    switch (widget) {
      case Material(:final color, :final shape):
        fill(widget, color);
        if (shape case OutlinedBorder(:final side)
            when side.style != BorderStyle.none) {
          fill(widget, side.color);
        }
      case ColoredBox(:final color):
        fill(widget, color);
      case DecoratedBox(decoration: BoxDecoration(:final color, :final border)):
        fill(widget, color);
        if (border != null && border.top.style != BorderStyle.none) {
          fill(widget, border.top.color);
        }
      // Icons are text too, drawn from an icon font.
      case RichText(:final text):
        if (_lightTexts.contains(text.style?.color)) {
          found.add('"${text.toPlainText()}" is ${text.style!.color}');
        }
    }
  }
  return found;
}

/// The whole app follows the phone's light or dark setting, or the choice in
/// Settings (`test/features/settings/appearance_test.dart` has the rest).
void main() {
  late BudgetHarness h;
  late FakeBackupFileService files;

  setUp(() {
    h = BudgetHarness();
    files = FakeBackupFileService();
  });

  Future<void> launch(
    WidgetTester tester,
    Brightness phone, {
    double height = 780,
  }) async {
    tester.view.physicalSize = Size(360, height) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Reduce motion: the mascot would never let the app settle.
    tester.platformDispatcher
      ..platformBrightnessTestValue = phone
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
          backupFileServiceProvider.overrideWithValue(files),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  void expectDark(WidgetTester tester, String screen) =>
      expect(_lightLeftovers(tester), isEmpty, reason: screen);

  List<SystemUiOverlayStyle> barStyles(WidgetTester tester) => tester
      .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      )
      .map((region) => region.value)
      .toList();

  bool isShadow(TourGuidePicture picture) {
    final image = picture.image;
    final source = image is ResizeImage ? image.imageProvider : image;
    return source is AssetImage &&
        source.assetName.contains(TourGuideImages.shadow);
  }

  /// The colors the mascot's ground shadow is drawn in.
  Set<Color?> shadowTints(WidgetTester tester) => tester
      .widgetList<TourGuidePicture>(find.byType(TourGuidePicture))
      .where(isShadow)
      .map((p) => p.color)
      .toSet();

  testWidgets('the check finds light colors when the phone is light', (
    tester,
  ) async {
    await h.onboard(tester);
    await launch(tester, Brightness.light);
    expect(_lightLeftovers(tester), isNotEmpty);
  });

  testWidgets('onboarding is dark, and only the shadow is recolored', (
    tester,
  ) async {
    await launch(tester, Brightness.dark);
    expectDark(tester, 'tour page 1');
    expect(shadowTints(tester), {AppPalette.dark.mascotShadow});
    final tinted = tester
        .widgetList<TourGuidePicture>(find.byType(TourGuidePicture))
        .where((p) => p.color != null);
    expect(tinted, hasLength(1));

    for (final page in ['tour page 2', 'tour page 3']) {
      await h.tapText(tester, 'Next');
      expectDark(tester, page);
    }
    await h.tapText(tester, 'Get started');
    for (var step = 1; step < 5; step++) {
      expectDark(tester, 'step $step');
      await h.tapText(tester, 'Continue');
    }
    expectDark(tester, 'step 5');
    await h.tapText(tester, 'Cash');
    expectDark(tester, 'account sheet');
    await h.tapText(tester, 'Save');
    await h.tapText(tester, 'Continue');
    await h.tapText(tester, 'Start tracking');
    expectDark(tester, 'step 6 with an error');
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await h.settle(tester);
    await h.tapText(tester, 'Start tracking');
    expect(find.text('Go to Home'), findsOneWidget);
    expectDark(tester, "You're all set!");
    expect(shadowTints(tester), {AppPalette.dark.mascotShadow});
  });

  testWidgets('every tab, sheet, dialog, and message is dark', (tester) async {
    await h.onboard(tester);
    // With an expense, Home and Insights show all their cards.
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              type: TransactionType.expense,
              amount: const Money(15000),
              occurredOn: DateTime.utc(2026, 11, 10),
              categoryId: wants,
            ),
          ),
    );
    // Tall, so whole screens are built and nothing has to be scrolled.
    await launch(tester, Brightness.dark, height: 3000);
    files.nextPick = encode(fullFile());
    final tabBar = find.byType(NavigationBar);
    Future<void> tab(String name) async {
      await tester.tap(find.descendant(of: tabBar, matching: find.text(name)));
      await h.settle(tester);
      expectDark(tester, name);
      expect(
        barStyles(tester),
        everyElement(AppSystemBars.styleFor(Brightness.dark)),
        reason: name,
      );
    }

    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await h.settle(tester);
    }

    Future<void> sheet(String button) async {
      await h.tapText(tester, button);
      expect(find.byType(AppSheetBody), findsOneWidget, reason: button);
      expectDark(tester, button);
      await back();
    }

    expectDark(tester, 'Home');
    await tester.tap(find.byTooltip(RegExp('^Notifications')));
    await h.settle(tester);
    expectDark(tester, 'Notifications');
    await back();

    await tab('Insights');
    expect(find.byType(WeekCard), findsOneWidget);
    expect(find.byType(AppBarChart), findsWidgets);
    expect(find.byType(AppLineChart), findsOneWidget);
    await sheet('Custom');

    await tab('Budget');
    await sheet('Wants');

    await tab('Activity');
    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    await tester.tap(find.widgetWithText(AppChoiceChip, 'Wants').last);
    await h.settle(tester);
    expectDark(tester, 'transaction sheet');
    await tester.tap(BudgetHarness.field('Date'));
    await h.settle(tester);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expectDark(tester, 'date picker');
    await h.tapText(tester, 'Cancel');
    await h.type(tester, 'Amount', '12');
    await h.tapText(tester, 'Save');
    expect(find.byType(SnackBar), findsOneWidget);
    expectDark(tester, 'snackbar');

    await openSettings(tester);
    expectDark(tester, 'Settings');
    await h.tapText(tester, 'Profile');
    expect(find.byType(ProfileScreen), findsOneWidget);
    expectDark(tester, 'Profile');
    await back();
    await sheet('Currency');
    await sheet('Month starts on');
    await sheet('Restore from backup');
    await h.tapText(tester, 'Categories');
    expectDark(tester, 'Categories');
    await sheet('Add category');
    await back();
    await h.tapText(tester, 'Income sources');
    expectDark(tester, 'Income sources');
    await sheet('Add income source');
  });

  testWidgets('switching the phone changes the open screen at once', (
    tester,
  ) async {
    await h.onboard(tester);
    await launch(tester, Brightness.light);
    Color? background() =>
        tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor;
    expect(background(), AppPalette.light.surface0);

    for (final phone in [Brightness.dark, Brightness.light]) {
      tester.platformDispatcher.platformBrightnessTestValue = phone;
      // One frame, no fade.
      await tester.pump();
      await tester.pump();
      final palette = phone == Brightness.dark
          ? AppPalette.dark
          : AppPalette.light;
      expect(background(), palette.surface0);
      expect(barStyles(tester), everyElement(AppSystemBars.styleFor(phone)));
      // Flutter's own buttons fade their icons, in 200 ms.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      if (phone == Brightness.dark) expectDark(tester, 'after the switch');
    }
  });

  // The intro tour has the mascot, so the choice is saved before setup here.
  for (final (choice, phone) in [
    (AppThemeMode.dark, Brightness.light),
    (AppThemeMode.light, Brightness.dark),
  ]) {
    testWidgets('${choice.name} on a ${phone.name} phone: the colors, the bar '
        'icons, and the shadow follow the choice', (tester) async {
      await h.run(
        tester,
        () => h.data.read(settingsRepositoryProvider).update(themeMode: choice),
      );
      await launch(tester, phone);

      final dark = choice == AppThemeMode.dark;
      final palette = dark ? AppPalette.dark : AppPalette.light;
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
        palette.surface0,
      );
      expect(shadowTints(tester), {palette.mascotShadow});
      expect(
        barStyles(tester),
        everyElement(AppSystemBars.styleFor(palette.brightness)),
      );
      if (dark) expectDark(tester, 'tour page 1');
    });
  }

  testWidgets('light: the mascot pictures are drawn as they are', (
    tester,
  ) async {
    await launch(tester, Brightness.light);
    expect(shadowTints(tester), {null});
  });
}
