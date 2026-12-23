import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/domain/models/app_settings.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/profile_avatar.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';
import 'package:uuid/uuid.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

/// Reads work, saving a name fails.
class _NameSaveFails extends LocalSettingsRepository {
  _NameSaveFails(super.db) : super(clock: budgetClock, uuid: const Uuid());

  @override
  Future<AppSettings> setProfileName(String? name) =>
      Future.error(StateError('disk full'));
}

void main() {
  late BudgetHarness h;
  late DateTime now;

  setUp(() {
    h = BudgetHarness();
    // Built from local time, so the test passes in every time zone.
    now = DateTime(2026, 11, 20, 9);
  });

  void usePhone(WidgetTester tester, {double textScale = 1}) {
    tester.view.physicalSize = const Size(1080, 2340); // 360 x 780 dp
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> launch(
    WidgetTester tester, {
    String? name,
    bool saveFails = false,
  }) async {
    await h.onboard(tester);
    if (name != null) {
      await h.run(
        tester,
        () => h.data.read(settingsRepositoryProvider).setProfileName(name),
      );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(() => now.toUtc()),
          if (saveFails)
            settingsRepositoryProvider.overrideWithValue(_NameSaveFails(h.db)),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byType(ProfileAvatar));
    await h.settle(tester);
    expect(find.text('Your name'), findsOneWidget);
  }

  Finder button(String label) => find.widgetWithText(AppButton, label);
  bool enabled(WidgetTester tester, String label) =>
      tester.widget<AppButton>(button(label)).onPressed != null;

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(button(label));
    await h.settle(tester);
  }

  Finder inAvatar(Finder f) =>
      find.descendant(of: find.byType(ProfileAvatar), matching: f);

  testWidgets('add, change, then remove the name', (tester) async {
    usePhone(tester);
    await launch(tester);
    expect(find.text('Good morning!'), findsOneWidget);
    expect(inAvatar(find.byIcon(AppIcons.user)), findsOneWidget);
    // The tab keeps its name.
    expect(find.text('Home'), findsOneWidget);

    await openSheet(tester);
    expect(enabled(tester, 'Save'), isFalse);
    expect(button('Remove name'), findsNothing);
    await tester.enterText(find.byType(TextField), '  ana  ');
    await h.settle(tester);
    await tapButton(tester, 'Save');
    expect(find.byType(AppSheetBody), findsNothing);
    expect(find.text('Name saved'), findsOneWidget);
    expect(find.text('Good morning, ana!'), findsOneWidget);
    expect(inAvatar(find.text('A')), findsOneWidget);

    await openSheet(tester);
    expect(enabled(tester, 'Save'), isFalse); // nothing changed yet
    await tester.enterText(find.byType(TextField), 'x' * 31);
    await h.settle(tester);
    expect(enabled(tester, 'Save'), isFalse);
    await tester.enterText(find.byType(TextField), 'Bea');
    await h.settle(tester);
    await tapButton(tester, 'Save');
    expect(find.text('Good morning, Bea!'), findsOneWidget);

    await openSheet(tester);
    await tapButton(tester, 'Remove name');
    expect(find.text('Name removed'), findsOneWidget);
    expect(find.text('Good morning!'), findsOneWidget);
    expect(inAvatar(find.byIcon(AppIcons.user)), findsOneWidget);
  });

  testWidgets('saving an emptied field removes the name', (tester) async {
    usePhone(tester);
    await launch(tester, name: 'Ana');
    await openSheet(tester);
    await tester.enterText(find.byType(TextField), '  ');
    await h.settle(tester);
    await tapButton(tester, 'Save');
    expect(find.text('Good morning!'), findsOneWidget);
  });

  testWidgets('a failed save says so and keeps what was typed', (tester) async {
    usePhone(tester);
    await launch(tester, name: 'Ana', saveFails: true);
    await openSheet(tester);
    await tester.enterText(find.byType(TextField), 'Bea');
    await h.settle(tester);
    await tapButton(tester, 'Save');

    expect(
      find.text("We couldn't save that. Please try again."),
      findsOneWidget,
    );
    expect(find.text('Bea'), findsOneWidget);
    expect(enabled(tester, 'Save'), isTrue);
    expect(find.text('Good morning, Ana!'), findsOneWidget);
  });

  testWidgets('the greeting is right after coming back to the app', (
    tester,
  ) async {
    usePhone(tester);
    await launch(tester, name: 'Ana');
    expect(find.text('Good morning, Ana!'), findsOneWidget);

    // The states a phone goes through, in order.
    void go(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    go([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    now = DateTime(2026, 11, 20, 19);
    go([
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await h.settle(tester);

    expect(find.text('Good evening, Ana!'), findsOneWidget);
  });

  testWidgets('one line is as tall as the title bar of other tabs', (
    tester,
  ) async {
    usePhone(tester);
    // The test font is much wider than the app's, so one line needs more
    // room here than on a phone.
    tester.view.physicalSize = const Size(2400, 2340); // 800 dp wide
    await launch(tester, name: 'Ana');
    final avatar = tester.getRect(find.byType(ProfileAvatar));
    final greeting = tester.getRect(find.text('Good morning, Ana!'));
    expect(avatar.top, 4);
    expect(avatar.right, 784); // 800 minus the 16 screen padding
    expect(greeting.center.dy, avatar.center.dy);
  });

  for (final name in ['W' * 30, 'Maria Cristina Dela Cruz Reyes']) {
    testWidgets('"$name" at 2x text: nothing clipped, circle in place', (
      tester,
    ) async {
      usePhone(tester, textScale: 2);
      await launch(tester, name: name);

      expect(tester.takeException(), isNull);
      final text = find.text('Good morning, $name!');
      final avatar = tester.getRect(find.byType(ProfileAvatar));
      final greeting = tester.getRect(text);
      expect(avatar, const Rect.fromLTWH(296, 4, 48, 48));
      expect(greeting.left, 16);
      expect(greeting.right, lessThanOrEqualTo(avatar.left - 12));

      // Laid out in full: every letter has a box inside the text's area.
      // Spaces are skipped, because one at a line's end may hang past it.
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)),
      );
      final plain = paragraph.text.toPlainText();
      for (var i = 0; i < plain.length; i++) {
        if (plain[i] == ' ') {
          continue;
        }
        final box = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: i, extentOffset: i + 1),
            )
            .single;
        expect(box.right, lessThanOrEqualTo(paragraph.size.width + 0.5));
        expect(box.bottom, lessThanOrEqualTo(paragraph.size.height + 0.5));
      }

      await openSheet(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
