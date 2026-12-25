import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/domain/models/app_settings.dart';
import 'package:trakki/features/dashboard/presentation/screens/overview_screen.dart';
import 'package:trakki/features/dashboard/presentation/screens/profile_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:trakki/features/settings/presentation/screens/settings_screen.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/buttons/app_icon_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/app_list_tile.dart';
import 'package:trakki/shared/widgets/display/profile_avatar.dart';
import 'package:trakki/shared/widgets/inputs/profile_name_field.dart';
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

/// Home's header and the Profile screen (PRD 6.13), in the whole app.
void main() {
  late BudgetHarness h;
  late DateTime now;

  // What fits beside the circle depends on the real font.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  setUp(() {
    h = BudgetHarness();
    // Built from local time, so the test passes in every time zone.
    now = DateTime(2026, 11, 20, 9);
  });

  void usePhone(
    WidgetTester tester, {
    double width = 360,
    double textScale = 1,
  }) {
    tester.view.physicalSize = Size(width * 3, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// [name] goes straight into the database, as a restored or older name
  /// does, so it can be longer than a user may type now.
  Future<void> launch(
    WidgetTester tester, {
    String? name,
    bool saveFails = false,
  }) async {
    await h.onboard(tester);
    if (name != null) {
      await h.run(
        tester,
        () => h.db
            .update(h.db.appSettingsTable)
            .write(AppSettingsTableCompanion(profileName: Value(name))),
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

  /// The circle on Home, then the first row of Settings.
  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.byType(ProfileAvatar));
    await h.settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(AppListTile, 'Profile'));
    await h.settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
  }

  void expectHome() {
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.byType(OverviewScreen), findsOneWidget);
  }

  /// Settings, with [subtitle] under "Profile".
  void expectSettings(String subtitle) {
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.widgetWithText(AppListTile, subtitle), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(AppListTile, subtitle),
        matching: find.text('Profile'),
      ),
      findsOneWidget,
    );
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Back'));
    await h.settle(tester);
  }

  final bellButton = find.widgetWithIcon(AppIconButton, AppIcons.bell);
  Finder button(String label) => find.widgetWithText(AppButton, label);
  bool enabled(WidgetTester tester, String label) =>
      tester.widget<AppButton>(button(label)).onPressed != null;

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label));
    await tester.tap(button(label));
    await h.settle(tester);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await h.settle(tester);
  }

  Finder inAvatar(Finder f) =>
      find.descendant(of: find.byType(ProfileAvatar), matching: f);

  RenderParagraph paragraph(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      );

  Matcher hasStyle(TextStyle style) => isA<TextStyle>()
      .having((s) => s.fontSize, 'size', style.fontSize)
      .having((s) => s.fontWeight, 'weight', style.fontWeight)
      .having((s) => s.color, 'color', style.color);
  final isLarge = hasStyle(AppTextStyles.headline);
  final isSmallAndGrey = hasStyle(AppTextStyles.bodySmall);

  /// No word of [text] is split over two lines or sticks out of its area.
  void expectWholeWords(WidgetTester tester, String text) {
    final p = paragraph(tester, text);
    for (final word in RegExp(r'\S+').allMatches(text)) {
      final boxes = p.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      expect(boxes.map((b) => b.top).toSet(), hasLength(1), reason: word[0]);
      expect(boxes.last.right, lessThanOrEqualTo(p.size.width + 0.5));
    }
  }

  testWidgets('add, change, then remove the name', (tester) async {
    usePhone(tester);
    await launch(tester);
    expect(find.text('Good morning'), findsOneWidget);
    expect(inAvatar(find.byIcon(AppIcons.user)), findsOneWidget);

    await openProfile(tester);
    expect(enabled(tester, 'Save'), isFalse);
    expect(button('Remove name'), findsNothing);
    await type(tester, '  ana  ');
    await tapButton(tester, 'Save');
    expectSettings('ana');
    expect(find.text('Name saved'), findsOneWidget);
    await back(tester);
    expectHome();
    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('ana'), findsOneWidget);
    expect(inAvatar(find.text('A')), findsOneWidget);

    await openProfile(tester);
    expect(enabled(tester, 'Save'), isFalse); // nothing changed yet
    await type(tester, 'x' * 16);
    expect(find.text(ProfileNameField.tooLongMessage), findsOneWidget);
    expect(enabled(tester, 'Save'), isFalse);
    await type(tester, 'x' * 15);
    expect(find.text(ProfileNameField.tooLongMessage), findsNothing);
    expect(enabled(tester, 'Save'), isTrue);
    await type(tester, 'Bea');
    await tapButton(tester, 'Save');
    expectSettings('Bea');
    await back(tester);
    expect(find.text('Bea'), findsOneWidget);

    await openProfile(tester);
    await tapButton(tester, 'Remove name');
    expectSettings(SettingsScreen.noNameLabel);
    expect(find.text('Name removed'), findsOneWidget);
    await back(tester);
    expectHome();
    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('Bea'), findsNothing);
    expect(inAvatar(find.byIcon(AppIcons.user)), findsOneWidget);
  });

  testWidgets('saving an emptied field removes the name', (tester) async {
    usePhone(tester);
    await launch(tester, name: 'Ana');
    await openProfile(tester);
    await type(tester, '  ');
    await tapButton(tester, 'Save');
    expectSettings(SettingsScreen.noNameLabel);
    await back(tester);
    expectHome();
    expect(find.text('Ana'), findsNothing);
  });

  testWidgets('a failed save says so and keeps what was typed', (tester) async {
    usePhone(tester);
    await launch(tester, name: 'Ana', saveFails: true);
    await openProfile(tester);
    await type(tester, 'Bea');
    await tapButton(tester, 'Save');

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(
      find.text("We couldn't save that. Please try again."),
      findsOneWidget,
    );
    expect(find.text('Bea'), findsOneWidget);
    expect(enabled(tester, 'Save'), isTrue);
  });

  testWidgets('Settings and Profile are under Home, with no Add button, and '
      'Back returns one screen at a time', (tester) async {
    usePhone(tester);
    await launch(tester, name: 'Ana');
    final add = find.byType(FloatingActionButton);
    int tab() =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    expect(add, findsOneWidget);

    await openProfile(tester);
    expect(find.text('Profile'), findsOneWidget);
    expect(tab(), 0);
    expect(add, findsNothing);
    await type(tester, 'Bea');
    await back(tester);
    expectSettings('Ana'); // leaving saves nothing
    expect(tab(), 0);
    expect(add, findsNothing);
    await back(tester);
    expectHome();
    expect(find.text('Ana'), findsOneWidget);
    expect(add, findsOneWidget);

    // The phone's own Back, and a tap on the Home tab.
    await openProfile(tester);
    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expectSettings('Ana');
    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expectHome();
    await openProfile(tester);
    await tester.tap(find.text('Home'));
    await h.settle(tester);
    expectHome();
    expect(add, findsOneWidget);
  });

  testWidgets('an older, longer name loads, and its edits are limited', (
    tester,
  ) async {
    final old = 'W' * 30;
    usePhone(tester);
    await launch(tester, name: old);
    expect(tester.takeException(), isNull);
    final name = paragraph(tester, old);
    expect(name.didExceedMaxLines, isTrue); // one line with an ellipsis
    expect(name.size.height, 28);

    await openProfile(tester);
    expect(find.text(old), findsOneWidget);
    expect(find.text(ProfileNameField.tooLongMessage), findsNothing);
    expect(enabled(tester, 'Save'), isFalse);
    expect(enabled(tester, 'Remove name'), isTrue);

    await type(tester, 'W' * 29);
    expect(find.text(ProfileNameField.tooLongMessage), findsOneWidget);
    expect(enabled(tester, 'Save'), isFalse);
    await type(tester, 'W' * 15);
    await tapButton(tester, 'Save');
    expectSettings('W' * 15);
    await back(tester);
    expectHome();
    expect(find.text('W' * 15), findsOneWidget);
  });

  testWidgets('the greeting is right after coming back to the app', (
    tester,
  ) async {
    usePhone(tester);
    await launch(tester, name: 'Ana');
    expect(find.text('Good morning'), findsOneWidget);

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

    expect(find.text('Good evening'), findsOneWidget);
  });

  testWidgets('the greeting over the name, then the circle and the bell', (
    tester,
  ) async {
    usePhone(tester);
    now = DateTime(2026, 11, 20, 13); // the longest greeting
    // No income, so the getting-started card shows under the header.
    await h.onboard(tester, income: null);
    await launch(tester, name: 'Ana');

    final avatar = tester.getRect(find.byType(ProfileAvatar));
    final greeting = tester.getRect(find.text('Good afternoon'));
    final name = tester.getRect(find.text('Ana'));
    expect(greeting.left, 16);
    expect(greeting.height, 18); // one line
    expect(name.left, greeting.left);
    expect(name.top, greeting.bottom);
    expect(paragraph(tester, 'Good afternoon').text.style, isSmallAndGrey);
    expect(paragraph(tester, 'Ana').text.style, isLarge);

    final bell = tester.getRect(bellButton);
    expect(bell.size, const Size(48, 48));
    expect(bell.right, 360 - 16);
    expect(avatar.size, const Size(48, 48));
    expect(avatar.right, bell.left);
    expect(bell.center.dy, avatar.center.dy);
    expect(greeting.right, lessThanOrEqualTo(avatar.left - 12));

    final card = tester.getRect(find.byType(GettingStartedCard));
    expect(card.top - avatar.bottom, 24);
  });

  testWidgets('without a name, the greeting is large', (tester) async {
    usePhone(tester);
    await launch(tester);
    expect(paragraph(tester, 'Good morning').text.style, isLarge);
  });

  // Below the buttons only when a word would not fit beside them.
  for (final (scale, name, below) in [
    (1.0, null, false),
    (1.0, 'Ana', false),
    (1.0, 'W' * 15, true),
    (2.0, null, true),
    (2.0, 'Ana', false),
    (2.0, 'Maximiliana', true),
    (2.0, 'W' * 15, true),
  ]) {
    testWidgets('320 dp at ${scale}x, name $name: whole words, nothing '
        'overflows', (tester) async {
      usePhone(tester, width: 320, textScale: scale);
      now = DateTime(2026, 11, 20, 13);
      await launch(tester, name: name);
      expect(tester.takeException(), isNull);

      final avatar = tester.getRect(find.byType(ProfileAvatar));
      final greeting = tester.getRect(find.text('Good afternoon'));
      expect(greeting.left, 16);
      expect(avatar.size, const Size(48, 48));
      expectWholeWords(tester, 'Good afternoon');
      final bell = tester.getRect(bellButton);
      expect(bell.size, const Size(48, 48));
      expect(bell.right, 320 - 16);
      expect(avatar.right, bell.left);
      expect(bell.center.dy, avatar.center.dy);
      if (below) {
        expect(greeting.top, greaterThanOrEqualTo(avatar.bottom));
      } else {
        expect(greeting.right, lessThanOrEqualTo(avatar.left - 12));
      }
      if (name != null) {
        final row = tester.getRect(find.text(name));
        expect(row.overlaps(avatar), isFalse);
        expect(row.overlaps(bell), isFalse);
        expect(row.top, greeting.bottom);
        expect(row.height, 28 * scale); // one line
        expect(row.right, lessThanOrEqualTo(320 - 16));
      }

      await openProfile(tester);
      await type(tester, 'x' * 16); // with the error showing
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(button('Save'));
      expect(tester.takeException(), isNull);
    });
  }
}
