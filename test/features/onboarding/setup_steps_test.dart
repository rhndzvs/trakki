import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:trakki/features/onboarding/presentation/widgets/setup_progress.dart';
import 'package:trakki/features/onboarding/presentation/widgets/start_day_grid.dart';
import 'package:trakki/features/onboarding/presentation/widgets/template_split_bar.dart';
import 'package:trakki/features/settings/presentation/screens/income_sources_screen.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/buttons/app_icon_button.dart';
import 'package:trakki/shared/widgets/cards/app_card.dart';
import 'package:trakki/shared/widgets/cards/choice_tile.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/app_progress_bar.dart';
import 'package:trakki/shared/widgets/feedback/warning_banner.dart';

import '../../data/test_harness.dart';
import '../../support/app_test_cleanup.dart';

// Midday UTC, so the phone's local day is Nov 20 in any common time zone.
DateTime _clock() => DateTime.utc(2026, 11, 20, 12);

/// The heading of each step, in order.
const List<String> _headings = [
  'What should we call you?',
  'Which currency do you use?',
  'When does your budget month start?',
  'Pick a starting plan',
  'Where is your money?',
  'Add your income',
];

const String _saveFailed =
    "We couldn't finish setting up, and nothing was saved. Please try again.";

const String _incomeNameTooLong = 'Keep the name to 30 characters or fewer.';

const String _later = "I'll add it later";

/// Saving always fails.
class _FailingFinish implements FinishOnboarding {
  @override
  Future<bool> call(OnboardingChoices choices) async =>
      throw StateError('disk full');
}

void main() {
  late AppDatabase db;

  // Tests normally draw every letter as a full square, much wider than the
  // real font. These check what fits, so they load the bundled one.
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
    // The back arrow's real shape, for the check on its drawn edge.
    await (FontLoader('packages/phosphor_flutter/PhosphorRegular')..addFont(
          rootBundle.load('packages/phosphor_flutter/lib/fonts/Phosphor.ttf'),
        ))
        .load();
  });

  setUp(() {
    db = openTestDatabase();
    closeDatabaseOnTearDown(db);
  });

  void useScreen(WidgetTester tester, {Size size = const Size(360, 780)}) {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pump();
    await tester.tap(find.text(text));
    await settleDatabase(tester);
  }

  /// Opens the app on step 1.
  Future<void> openSetup(WidgetTester tester, {bool failSave = false}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(_clock),
          if (failSave)
            finishOnboardingProvider.overrideWithValue(_FailingFinish()),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await settleDatabase(tester);
    await tap(tester, 'Skip');
  }

  Future<void> goToStep(WidgetTester tester, int step) async {
    for (var i = 1; i < step; i++) {
      await tap(tester, 'Continue');
    }
  }

  Future<void> backButton(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Back'));
    await settleDatabase(tester);
  }

  Future<void> backGesture(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settleDatabase(tester);
  }

  void expectStep(int step) {
    for (final (i, heading) in _headings.indexed) {
      expect(
        find.text(heading),
        i == step - 1 ? findsOneWidget : findsNothing,
        reason: '$heading on step $step',
      );
    }
    expect(find.text('Step $step of 6'), findsOneWidget);
  }

  bool isSelected(WidgetTester tester, String title) => tester
      .widget<ChoiceTile>(find.widgetWithText(ChoiceTile, title))
      .selected;

  String fieldText(WidgetTester tester, int index) => tester
      .widget<EditableText>(find.byType(EditableText).at(index))
      .controller
      .text;

  Future<AppSettingsRow?> settings(WidgetTester tester) =>
      tester.runAsync(() => db.select(db.appSettingsTable).getSingle());

  Future<List<IncomeSourceRow>> sources(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.incomeSourcesTable).get()))!;

  testWidgets('six steps in order, one question each, with a second button '
      'only on the last', (tester) async {
    final handle = tester.ensureSemantics();
    useScreen(tester);
    await openSetup(tester);

    for (var step = 1; step <= 6; step++) {
      expectStep(step);
      expect(find.bySemanticsLabel('Step $step of 6'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.text(_later), step == 6 ? findsOneWidget : findsNothing);
      if (step < 6) {
        await tap(tester, 'Continue');
      }
    }
    expect(find.text('Start tracking'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('back, by button and gesture, keeps every answer', (
    tester,
  ) async {
    useScreen(tester);
    await openSetup(tester);

    await tester.enterText(find.byType(TextField), 'Ana');
    await tap(tester, 'Continue');
    await tap(tester, 'US Dollar');
    await tap(tester, 'Continue');
    expect(
      find.text('Your budget resets on this day, like payday.'),
      findsOneWidget,
    );
    expect(find.text('Starts again every 1st'), findsOneWidget);
    await tap(tester, '3');
    await tap(tester, 'Continue');
    await tap(tester, 'Blank');
    await tap(tester, 'Continue');
    await tap(tester, 'Continue');
    await tester.enterText(find.byType(TextField).at(0), 'Internship');
    await tester.enterText(find.byType(TextField).at(1), '700');
    await tap(tester, 'Per day');

    await backButton(tester);
    expectStep(5);
    await backGesture(tester);
    expectStep(4);
    expect(isSelected(tester, 'Blank'), isTrue);
    // Another template keeps the pay model.
    await tap(tester, 'With family');
    await backGesture(tester);
    expectStep(3);
    expect(find.text('Starts again every 3rd'), findsOneWidget);
    await backButton(tester);
    expectStep(2);
    expect(isSelected(tester, 'US Dollar'), isTrue);
    await backGesture(tester);
    expectStep(1);
    expect(fieldText(tester, 0), 'Ana');

    // Step 1 goes back to the tour, and the answers survive that too.
    await backGesture(tester);
    expect(find.text('Welcome to Trakki'), findsOneWidget);
    await tap(tester, 'Skip');
    expect(fieldText(tester, 0), 'Ana');

    await goToStep(tester, 6);
    expectStep(6);
    expect(fieldText(tester, 0), 'Internship');
    expect(fieldText(tester, 1), startsWith('700'));
    expect(isSelected(tester, 'Per day'), isTrue);

    // Nothing is saved until the last step.
    final before = await settings(tester);
    expect(before?.profileName, isNull);
    expect(before?.currencyCode, 'PHP');
    expect(before?.periodStartDay, 1);
    expect(before?.onboardingDone, isFalse);
    expect(
      await tester.runAsync(() => db.select(db.categoriesTable).get()),
      isEmpty,
    );

    await tap(tester, 'Start tracking');
    await tap(tester, 'Go to Home');
    expect(find.byType(AppShell), findsOneWidget);
    final after = await settings(tester);
    expect(after?.profileName, 'Ana');
    expect(after?.currencyCode, 'USD');
    expect(after?.periodStartDay, 3);
    expect(after?.onboardingDone, isTrue);
  });

  testWidgets('step 4: 50/30/20, With family, and Blank, with the first one '
      'selected', (tester) async {
    useScreen(tester);
    await openSetup(tester);
    await goToStep(tester, 4);

    expect(
      find.text('How your money gets split. You can change it later.'),
      findsOneWidget,
    );
    final tiles = tester.widgetList<ChoiceTile>(find.byType(ChoiceTile));
    expect(tiles.map((t) => t.title), ['50/30/20', 'With family', 'Blank']);
    expect(tiles.map((t) => t.selected), [true, false, false]);
    expect(tiles.map((t) => t.icon), [
      AppIcons.chartPieSlice,
      AppIcons.heart,
      AppIcons.squaresFour,
    ]);
  });

  testWidgets('step 4: each bar shows the split, and the text says the same '
      'percentages', (tester) async {
    final handle = tester.ensureSemantics();
    useScreen(tester);
    await openSetup(tester);
    await goToStep(tester, 4);

    Finder barOf(String title) => find.descendant(
      of: find.widgetWithText(ChoiceTile, title),
      matching: find.byType(TemplateSplitBar),
    );
    expect(barOf('Blank'), findsNothing);

    for (final template in [
      StarterTemplates.fiftyThirtyTwenty,
      StarterTemplates.withFamily,
    ]) {
      final categories = template.categories;
      final bar = barOf(template.name);
      final segments = find.descendant(
        of: bar,
        matching: find.byType(ColoredBox),
      );
      expect(
        tester.widgetList<ColoredBox>(segments).map((s) => s.color),
        categories.map((c) => CategoryColors.byKey[c.colorKey]),
      );
      final gaps = AppStroke.thin * (categories.length - 1);
      final width = tester.getSize(bar).width - gaps;
      for (final (i, category) in categories.indexed) {
        expect(
          tester.getSize(segments.at(i)).width,
          moreOrLessEquals(
            width * category.allocationValue / 10000,
            epsilon: 0.5,
          ),
          reason: '${template.name}: ${category.name}',
        );
      }

      final description = tester
          .widget<ChoiceTile>(find.widgetWithText(ChoiceTile, template.name))
          .description!;
      for (final category in categories) {
        expect(
          description.toLowerCase(),
          contains(
            '${category.name.toLowerCase()} '
            '${category.allocationValue ~/ 100}%',
          ),
        );
      }
      // Nothing extra for the bar: only the name and the description.
      expect(
        tester.getSemantics(find.widgetWithText(ChoiceTile, template.name)),
        isSemantics(label: '${template.name}\n$description'),
      );
    }
    handle.dispose();
  });

  testWidgets('no template picks Per day', (tester) async {
    useScreen(tester);
    await openSetup(tester);
    await goToStep(tester, 4);

    for (final template in StarterTemplates.all) {
      await tap(tester, template.name);
      await tap(tester, 'Continue');
      await tap(tester, 'Continue');
      expect(isSelected(tester, 'Fixed'), isTrue, reason: template.name);
      expect(isSelected(tester, 'Per day'), isFalse, reason: template.name);
      await backButton(tester);
      await backButton(tester);
    }
  });

  testWidgets('a name that is too long stops Continue; a blank one does not', (
    tester,
  ) async {
    useScreen(tester);
    await openSetup(tester);

    await tester.enterText(find.byType(TextField), 'x' * 16);
    await tester.pump();
    final main = find.widgetWithText(AppButton, 'Continue');
    expect(tester.widget<AppButton>(main).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '  ');
    await tester.pump();
    await goToStep(tester, 6);
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await tap(tester, 'Start tracking');
    await tap(tester, 'Go to Home');

    expect(find.byType(AppShell), findsOneWidget);
    expect((await settings(tester))?.profileName, isNull);
  });

  testWidgets('step 6:a blank name is saved as Salary', (tester) async {
    useScreen(tester);
    await openSetup(tester);
    await goToStep(tester, 6);

    // Only a hint: nothing is typed in the field, and nothing says optional.
    expect(find.text('e.g. Salary'), findsOneWidget);
    expect(find.text('Salary'), findsNothing);
    expect(fieldText(tester, 0), isEmpty);
    expect(find.textContaining('optional'), findsNothing);

    await tester.enterText(find.byType(TextField).at(0), '   ');
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await tap(tester, 'Start tracking');
    await tap(tester, 'Go to Home');

    expect(find.byType(AppShell), findsOneWidget);
    final source = (await sources(tester)).single;
    expect(source.name, 'Salary');
    expect(source.amountMinor, 500000);
  });

  testWidgets('step 6:a name over 30 characters shows an error and saves '
      'nothing', (tester) async {
    useScreen(tester);
    await openSetup(tester);
    await goToStep(tester, 6);
    await tester.enterText(find.byType(TextField).at(1), '5000');

    // The error shows while typing, before any tap.
    await tester.enterText(find.byType(TextField).at(0), 'x' * 31);
    await settleDatabase(tester);
    expect(find.text(_incomeNameTooLong), findsOneWidget);

    await tap(tester, 'Start tracking');
    expectStep(6);
    expect((await settings(tester))?.onboardingDone, isFalse);
    expect(await sources(tester), isEmpty);

    // Spaces around it do not count.
    await tester.enterText(find.byType(TextField).at(0), ' ${'x' * 30} ');
    await settleDatabase(tester);
    expect(find.text(_incomeNameTooLong), findsNothing);
    await tap(tester, 'Start tracking');
    await tap(tester, 'Go to Home');
    expect(find.byType(AppShell), findsOneWidget);
    expect((await sources(tester)).single.name, 'x' * 30);
  });

  for (final (payModel, error) in [
    ('Fixed', 'Enter an amount above zero.'),
    ('Per day', 'Enter a daily rate above zero.'),
  ]) {
    testWidgets('step 6,$payModel: no amount or zero shows the error and '
        'saves nothing', (tester) async {
      useScreen(tester);
      await openSetup(tester);
      await goToStep(tester, 6);
      await tap(tester, payModel);
      expect(find.text(error), findsNothing);

      for (final amount in ['', '0']) {
        await tester.enterText(find.byType(TextField).at(1), amount);
        await tap(tester, 'Start tracking');

        expect(find.text(error), findsOneWidget, reason: '"$amount"');
        expectStep(6);
        expect((await settings(tester))?.onboardingDone, isFalse);
        expect(await sources(tester), isEmpty);
        expect(
          await tester.runAsync(() => db.select(db.categoriesTable).get()),
          isEmpty,
        );
      }

      await tester.enterText(find.byType(TextField).at(1), '700');
      // The error fades out into the helper text.
      await settleDatabase(tester);
      expect(find.text(error), findsNothing);
      await tap(tester, 'Start tracking');
      await tap(tester, 'Go to Home');
      expect(find.byType(AppShell), findsOneWidget);
      expect((await sources(tester)).single.amountMinor, 70000);
    });
  }

  testWidgets("step 6:I'll add it later saves everything but the income, "
      'whatever is typed there, and the app works without it', (tester) async {
    useScreen(tester);
    await openSetup(tester);
    await tester.enterText(find.byType(TextField), 'Ana');
    await goToStep(tester, 6);
    // A name that is too long, an amount, and the errors of a failed try.
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.enterText(find.byType(TextField).at(0), 'x' * 31);
    await tap(tester, 'Start tracking');
    expect(find.text('Enter an amount above zero.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), '5000');

    await tap(tester, _later);
    await tap(tester, 'Go to Home');

    expect(await sources(tester), isEmpty);
    expect(
      await tester.runAsync(() => db.select(db.periodIncomeTable).get()),
      isEmpty,
    );
    final saved = await settings(tester);
    expect(saved?.onboardingDone, isTrue);
    expect(saved?.profileName, 'Ana');

    // Home: what to do next, and the Balance of the Cash account.
    expect(find.byType(BalanceCard), findsOneWidget);
    expect(find.text('1 of 3 done'), findsOneWidget);
    await tap(tester, 'Add your income');
    expect(find.byType(IncomeSourcesScreen), findsOneWidget);
    await backGesture(tester);

    // Budget: the plan is there, with one way to add income and no warning.
    await tap(tester, 'Budget');
    expect(find.text('No income for this period yet'), findsOneWidget);
    expect(find.text('Needs'), findsOneWidget);
    expect(find.byType(WarningBanner), findsNothing);
    await tap(tester, 'Add income');
    expect(find.byType(IncomeSourcesScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("step 6:when I'll add it later cannot save, it says so", (
    tester,
  ) async {
    useScreen(tester);
    await openSetup(tester, failSave: true);
    await goToStep(tester, 6);
    await tap(tester, _later);
    expectStep(6);
    expect(find.text(_saveFailed), findsOneWidget);
  });

  testWidgets('closing the keyboard or tapping outside leaves no focus', (
    tester,
  ) async {
    useScreen(tester);
    await openSetup(tester);

    bool focused(int index) => tester
        .widget<EditableText>(find.byType(EditableText).at(index))
        .focusNode
        .hasFocus;
    Future<void> keyboard(double height) async {
      tester.view.viewInsets = FakeViewPadding(bottom: height * 3);
      await settleDatabase(tester);
    }

    await tester.tap(find.byType(TextField));
    await keyboard(250);
    expect(focused(0), isTrue);
    await keyboard(0);
    expect(focused(0), isFalse);

    await goToStep(tester, 6);
    await tester.tap(find.byType(TextField).at(0));
    await keyboard(250);
    await tester.enterText(find.byType(TextField).at(1), '12345');
    // Until the page has scrolled the field into view.
    await settleDatabase(tester);
    expect(focused(1), isTrue);
    await tester.tap(find.text('Step 6 of 6'));
    await tester.pump();
    expect(focused(0) || focused(1), isFalse);
    expect(fieldText(tester, 1), '12,345.00');
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('at ${scale}x text, Continue never moves, and the last step '
        'has its second button there', (tester) async {
      useScreen(tester);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openSetup(tester);

      Rect button(String label) =>
          tester.getRect(find.widgetWithText(AppButton, label));
      final place = button('Continue');
      for (var step = 2; step <= 5; step++) {
        await tap(tester, 'Continue');
        expect(button('Continue'), place, reason: 'step $step');
      }
      await tap(tester, 'Continue');
      expect(button(_later), place);
      expect(button('Start tracking').size, place.size);
      expect(button('Start tracking').bottom, place.top - AppSpacing.xs);
    });
  }

  testWidgets('each step starts at the top', (tester) async {
    useScreen(tester, size: const Size(320, 568));
    await openSetup(tester);
    await goToStep(tester, 2);

    // Scrolls the currency list down.
    await tap(tester, 'Chinese Yuan');
    await tap(tester, 'Continue');
    await tap(tester, 'Continue');
    expectStep(4);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(scroll.position.pixels, 0);
  });

  /// The x of the back arrow's leftmost drawn pixel, on the screen.
  Future<double> arrowLeft(WidgetTester tester) async {
    const ratio = 4.0;
    final icon = find.byIcon(AppIcons.caretLeft);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.ancestor(of: icon, matching: find.byType(RepaintBoundary)).first,
    );
    final box = tester
        .getRect(icon)
        .shift(-boundary.localToGlobal(Offset.zero));
    final found = await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: ratio);
      final data = (await image.toByteData())!;
      final width = image.width;
      image.dispose();
      for (var x = (box.left * ratio).floor(); x < box.right * ratio; x++) {
        for (var y = (box.top * ratio).floor(); y < box.bottom * ratio; y++) {
          final pixel = (y * width + x) * 4;
          // Dark and solid: the arrow, not the light screen behind it.
          if (data.getUint8(pixel) < 128 && data.getUint8(pixel + 3) > 128) {
            return x / ratio;
          }
        }
      }
      return null;
    });
    expect(found, isNotNull, reason: 'no arrow drawn');
    return found! + boundary.localToGlobal(Offset.zero).dx;
  }

  for (final (size, scale) in [
    (const Size(360, 780), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    testWidgets('${size.width.toInt()} x ${size.height.toInt()} at ${scale}x '
        'text: back, step, bar, and question in order on one left edge, and '
        'the top stays put', (tester) async {
      useScreen(tester, size: size);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openSetup(tester);

      const edge = AppSpacing.screenPadding;
      final back = find.widgetWithIcon(AppIconButton, AppIcons.caretLeft);
      final bar = find.descendant(
        of: find.byType(SetupProgress),
        matching: find.byType(AppProgressBar),
      );
      final firstInputs = [
        find.byType(TextField),
        find.byType(ChoiceTile),
        find.byType(StartDayGrid),
        find.byType(ChoiceTile),
        find.byType(AppCard),
        find.byType(TextField),
      ];
      (Rect, Rect, Rect) top(int step) => (
        tester.getRect(back),
        tester.getRect(find.text('Step $step of 6')),
        tester.getRect(bar),
      );

      final first = top(1);
      for (var step = 1; step <= 6; step++) {
        final (backRect, stepRect, barRect) = top(step);
        final question = tester.getRect(find.text(_headings[step - 1]));

        expect(stepRect.top, greaterThanOrEqualTo(backRect.bottom));
        expect(barRect.top, greaterThan(stepRect.bottom));
        expect(question.top, moreOrLessEquals(barRect.bottom + AppSpacing.xl));

        expect(stepRect.left, edge);
        expect(
          tester.widget<Text>(find.text('Step $step of 6')).textAlign,
          isNull,
          reason: 'left-aligned by default',
        );
        expect(barRect.left, edge);
        expect(barRect.right, size.width - edge);
        expect(question.left, edge);
        expect(tester.getRect(firstInputs[step - 1].first).left, edge);

        expect(await arrowLeft(tester), moreOrLessEquals(edge, epsilon: 0.5));
        expect(backRect.left, greaterThanOrEqualTo(0));
        expect(backRect.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
        expect(
          backRect.height,
          greaterThanOrEqualTo(AppSpacing.minTouchTarget),
        );

        expect(top(step), first, reason: 'step $step moved the top');
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -120),
        );
        await tester.pump();
        expect(top(step), first, reason: 'scrolling step $step moved the top');
        // Some steps are short enough not to scroll. On the small screen the
        // currencies always do, which shows the drag works.
        if (step == 2 && scale == 2) {
          expect(
            tester.getRect(find.text(_headings[1])).top,
            lessThan(question.top),
          );
        }

        if (step < 6) {
          await tap(tester, 'Continue');
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  group('320 x 568 at 2x text', () {
    const screen = Rect.fromLTWH(0, 0, 320, 568);

    void small(WidgetTester tester) {
      useScreen(tester, size: screen.size);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    void expectInside(WidgetTester tester, Finder finder, Rect area) {
      final rect = tester.getRect(finder);
      expect(
        area.contains(rect.topLeft) &&
            rect.right <= area.right &&
            rect.bottom <= area.bottom,
        isTrue,
        reason: '$rect is not inside $area',
      );
    }

    /// No text on the setup screen ends in "…".
    void expectNothingCutOff(WidgetTester tester) {
      final texts = find.descendant(
        of: find.byType(OnboardingScreen),
        matching: find.byType(RichText),
      );
      for (final element in texts.evaluate()) {
        final paragraph = element.renderObject! as RenderParagraph;
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: paragraph.text.toPlainText(),
        );
      }
    }

    testWidgets('every step fits, whole, with its buttons on screen', (
      tester,
    ) async {
      small(tester);
      await openSetup(tester);
      for (var step = 1; step <= 6; step++) {
        expectStep(step);
        final main = step == 6 ? 'Start tracking' : 'Continue';
        expectInside(tester, find.text('Step $step of 6'), screen);
        expectInside(tester, find.widgetWithText(AppButton, main), screen);
        if (step == 6) {
          expectInside(tester, find.widgetWithText(AppButton, _later), screen);
        }
        expectNothingCutOff(tester);
        expect(tester.takeException(), isNull);
        if (step < 6) {
          await tap(tester, 'Continue');
        }
      }
    });

    for (final (step, field, main) in [
      (1, 0, 'Continue'),
      (6, 0, 'Start tracking'),
      (6, 1, 'Start tracking'),
    ]) {
      testWidgets('step $step, field $field: the field and the main button '
          'stay above the keyboard', (tester) async {
        small(tester);
        await openSetup(tester);
        await goToStep(tester, step);

        final input = find.byType(EditableText).at(field);
        await tester.ensureVisible(input);
        await tester.pump();
        await tester.tap(input);
        await tester.pump();
        const keyboard = 250.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: keyboard * 3);
        await settleDatabase(tester);

        final button = find.widgetWithText(AppButton, main);
        expectInside(
          tester,
          button,
          Rect.fromLTRB(0, 0, screen.width, screen.height - keyboard),
        );
        // Between the progress and the buttons.
        expectInside(
          tester,
          input,
          Rect.fromLTRB(
            0,
            tester.getRect(find.text('Step $step of 6')).bottom,
            screen.width,
            tester.getRect(button).top,
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('every try without an amount scrolls to the error', (
      tester,
    ) async {
      small(tester);
      await openSetup(tester);
      await goToStep(tester, 6);

      final button = find.widgetWithText(AppButton, 'Start tracking');
      final scroll = find.byType(SingleChildScrollView);
      for (var attempt = 1; attempt <= 2; attempt++) {
        // Back to the top, where the amount is out of sight.
        await tester.drag(scroll, const Offset(0, 2000));
        await settleDatabase(tester);
        expect(
          tester.getRect(find.byType(TextField).at(1)).top,
          greaterThan(tester.getRect(button).top),
        );

        await tester.tap(button);
        await settleDatabase(tester);
        expectInside(
          tester,
          find.text('Enter an amount above zero.'),
          tester.getRect(scroll),
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('with a long name and no amount, every try scrolls to the '
        'name first', (tester) async {
      small(tester);
      await openSetup(tester);
      await goToStep(tester, 6);
      await tester.enterText(find.byType(TextField).at(0), 'x' * 31);
      await settleDatabase(tester);

      final button = find.widgetWithText(AppButton, 'Start tracking');
      final scroll = find.byType(SingleChildScrollView);
      for (var attempt = 1; attempt <= 2; attempt++) {
        // Down to the amount, where the name is out of sight.
        await tester.drag(scroll, const Offset(0, -2000));
        await settleDatabase(tester);
        expect(
          tester.getRect(find.text(_incomeNameTooLong)).bottom,
          lessThan(tester.getRect(scroll).top),
        );

        await tester.tap(button);
        await settleDatabase(tester);
        expectInside(
          tester,
          find.text(_incomeNameTooLong),
          tester.getRect(scroll),
        );
        expect(find.text('Enter an amount above zero.'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a failed save says so in view, and keeps the answers', (
      tester,
    ) async {
      small(tester);
      await openSetup(tester, failSave: true);
      await goToStep(tester, 6);
      await tester.enterText(find.byType(TextField).at(0), 'Allowance');
      await tester.enterText(find.byType(TextField).at(1), '5000');
      await tap(tester, 'Start tracking');

      expect(find.byType(AppShell), findsNothing);
      expectStep(6);
      expect(fieldText(tester, 0), 'Allowance');
      final button = find.widgetWithText(AppButton, 'Start tracking');
      expectInside(tester, button, screen);
      final banner = tester.getRect(find.text(_saveFailed));
      expect(banner.top, lessThan(tester.getRect(button).top));
      expect(banner.bottom, greaterThan(0));
      expect(tester.takeException(), isNull);
    });
  });
}
