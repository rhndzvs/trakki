import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_night_mode.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/app/theme/app_system_bars.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/app_theme_mode.dart';
import 'package:trakki/shared/widgets/display/section_header.dart';
import 'package:trakki/shared/widgets/inputs/app_segmented_control.dart';

import '../../domain/backup/backup_fixtures.dart';
import '../../support/app_fonts.dart';
import '../../support/app_test_cleanup.dart';
import '../../support/fake_backup_file_service.dart';
import '../budget/budget_test_harness.dart';

/// Settings, Appearance: System, Light, or Dark (PRD.md section 6.9).
void main() {
  late BudgetHarness h;
  late FakeBackupFileService files;

  /// What Android was told, in order.
  late List<Object?> nightModes;

  /// Makes Android's side fail.
  var androidFails = false;

  setUpAll(loadAppFonts);

  setUp(() {
    h = BudgetHarness();
    files = FakeBackupFileService();
    nightModes = [];
    androidFails = false;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(AppNightMode.channel, (call) async {
      expect(call.method, AppNightMode.setMethod);
      nightModes.add(call.arguments);
      if (androidFails) throw PlatformException(code: 'broken');
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(AppNightMode.channel, null),
    );
  });

  Future<void> launch(
    WidgetTester tester, {
    Brightness phone = Brightness.light,
    double width = 360,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 2400) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher
      ..platformBrightnessTestValue = phone
      ..textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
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

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await h.settle(tester);
  }

  final control = find.byType(AppSegmentedControl<AppThemeMode>);

  AppThemeMode selected(WidgetTester tester) =>
      tester.widget<AppSegmentedControl<AppThemeMode>>(control).selected;

  /// The screen and the system bars are all in [theme].
  void expectTheme(WidgetTester tester, Brightness theme) {
    final palette = theme == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      palette.surface0,
    );
    expect(
      tester
          .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
            find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          )
          .map((region) => region.value),
      everyElement(AppSystemBars.styleFor(theme)),
    );
  }

  testWidgets('one group with three options, System first and selected', (
    tester,
  ) async {
    await h.onboard(tester);
    await launch(tester);
    await openSettings(tester);

    expect(find.widgetWithText(SectionHeader, 'Appearance'), findsOneWidget);
    expect(
      tester
          .widget<AppSegmentedControl<AppThemeMode>>(control)
          .segments
          .map((s) => s.label),
      ['System', 'Light', 'Dark'],
    );
    expect(selected(tester), AppThemeMode.system);
  });

  for (final phone in Brightness.values) {
    testWidgets('each choice applies at once and Android hears it '
        '(${phone.name} phone)', (tester) async {
      await h.onboard(tester);
      await launch(tester, phone: phone);
      await openSettings(tester);
      expectTheme(tester, phone);
      expect(nightModes, ['system']);

      await h.tapText(tester, 'Dark');
      expect(selected(tester), AppThemeMode.dark);
      expectTheme(tester, Brightness.dark);

      await h.tapText(tester, 'Light');
      expectTheme(tester, Brightness.light);

      await h.tapText(tester, 'System');
      expectTheme(tester, phone);
      expect(nightModes, ['system', 'dark', 'light', 'system']);

      // Tapping the selected one again does nothing.
      await h.tapText(tester, 'System');
      expect(nightModes, hasLength(4));
    });
  }

  testWidgets('the choice is there on the next start', (tester) async {
    await h.onboard(tester);
    await launch(tester);
    await openSettings(tester);
    await h.tapText(tester, 'Dark');
    await h.close(tester);
    nightModes.clear();

    await launch(tester);

    expectTheme(tester, Brightness.dark);
    // Said again on every start, in case Android lost it.
    expect(nightModes, ['dark']);
    // The phone's own switch no longer matters.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await h.settle(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await h.settle(tester);
    expectTheme(tester, Brightness.dark);
  });

  testWidgets('a restore brings the backup\'s choice', (tester) async {
    await h.onboard(tester);
    await launch(tester);
    await openSettings(tester);
    await h.tapText(tester, 'Light');

    // The file was made on Dark.
    files.nextPick = encode(fullFile());
    await h.tapText(tester, 'Restore from backup');
    await h.tapText(tester, 'Replace all data');

    expect(selected(tester), AppThemeMode.dark);
    expectTheme(tester, Brightness.dark);
    expect(nightModes, ['system', 'light', 'dark']);
  });

  testWidgets('it still works when Android refuses', (tester) async {
    androidFails = true;
    await h.onboard(tester);
    await launch(tester);
    await openSettings(tester);
    await h.tapText(tester, 'Dark');
    expectTheme(tester, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('labels are whole on a small phone with large text', (
    tester,
  ) async {
    await h.onboard(tester);
    await launch(tester, width: 320, textScale: 2);
    await openSettings(tester);

    for (final label in ['System', 'Light', 'Dark']) {
      await h.tapText(tester, label);
      final text = find.descendant(of: control, matching: find.text(label));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: label);
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(
          paragraph.getMaxIntrinsicWidth(double.infinity) - 0.01,
        ),
        reason: label,
      );
      // Drawn inside the control, and never smaller than the smallest style.
      final drawn = tester.getRect(text);
      final box = tester.getRect(control);
      expect(drawn.left, greaterThanOrEqualTo(box.left), reason: label);
      expect(drawn.right, lessThanOrEqualTo(box.right), reason: label);
      final drawnSize = 14 * 2 * drawn.width / paragraph.size.width;
      expect(drawnSize, greaterThanOrEqualTo(12), reason: label);
    }
    expect(tester.takeException(), isNull);
  });
}
