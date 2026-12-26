import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_system_bars.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:trakki/features/settings/presentation/screens/settings_screen.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:uuid/uuid.dart';

import '../data/test_harness.dart';
import '../support/app_test_cleanup.dart';
import '../support/open_settings.dart';

// Midday UTC, so the phone's local day is Nov 20 in any common time zone.
final DateTime _now = DateTime.utc(2026, 11, 20, 12);
DateTime _clock() => _now;

/// Starts the app on [db], like a fresh launch.
Future<void> _launch(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(
    ProviderScope(
      // A new key per launch, so every launch is a cold start.
      key: UniqueKey(),
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(_clock),
      ],
      child: const TrakkiApp(),
    ),
  );
  unmountOnTearDown(tester);
  await _settle(tester);
}

/// Lets database work, redirects, and page transitions finish (about a
/// second of app time).
Future<void> _settle(WidgetTester tester) => settleDatabase(tester);

Future<void> _tap(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await _settle(tester);
}

/// Continues through [times] setup steps with their current answers.
Future<void> _continue(WidgetTester tester, {required int times}) async {
  for (var i = 0; i < times; i++) {
    await _tap(tester, 'Continue');
  }
}

Future<T> _db<T>(WidgetTester tester, Future<T> Function() work) async =>
    (await tester.runAsync(work)) as T;

void main() {
  late AppDatabase db;

  setUp(() {
    db = openTestDatabase();
    closeDatabaseOnTearDown(db);
  });

  /// A phone-sized screen (360 × 780 dp).
  void usePhoneScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> markOnboardingDone(WidgetTester tester) => _db(
    tester,
    () => LocalSettingsRepository(
      db,
      clock: _clock,
      uuid: const Uuid(),
    ).update(onboardingDone: true),
  );

  /// Tears the app down inside the test, so no database stream is left
  /// open when the database closes.
  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await _settle(tester);
  }

  testWidgets('a new user is sent to onboarding', (tester) async {
    usePhoneScreen(tester);
    await _launch(tester, db);

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Welcome to Trakki'), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a returning user goes straight to the shell', (tester) async {
    usePhoneScreen(tester);
    await markOnboardingDone(tester);

    await _launch(tester, db);

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(nav.selectedIndex, 0);
    // The tab label only: the screen's title is a greeting.
    expect(find.text('Home'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^Good \w+!$')), findsOneWidget);
    expect(find.text('Overview'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('finishing the flow lands in the shell with data saved', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await _launch(tester, db);

    await _tap(tester, 'Skip');
    expect(find.text('What should we call you?'), findsOneWidget);
    await _continue(tester, times: 3);

    await _tap(tester, 'With family');
    await _continue(tester, times: 2);

    // No template picks Per day for the user.
    expect(find.text('Amount each month'), findsOneWidget);
    await _tap(tester, 'Per day');
    expect(find.text('Daily rate'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Internship');
    await tester.enterText(find.byType(TextField).at(1), '700');
    await _tap(tester, 'Start tracking');
    await _tap(tester, 'Go to Home');

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);

    final categories = await _db(
      tester,
      () => db.select(db.categoriesTable).get(),
    );
    expect(categories, hasLength(4));
    final source = (await _db(
      tester,
      () => db.select(db.incomeSourcesTable).get(),
    )).single;
    expect(source.name, 'Internship');
    expect(source.amountMinor, 70000);
    final periodRows = await _db(
      tester,
      () => db.select(db.periodIncomeTable).get(),
    );
    expect(periodRows.single.periodKey, '2026-11');
    expect(periodRows.single.amountMinor, 70000);
    await closeApp(tester);
  });

  testWidgets('setup takes an optional name, and Home greets with it', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await _launch(tester, db);
    await _tap(tester, 'Skip');
    expect(find.text('Your name'), findsOneWidget);

    // Too long: an error, and Continue does nothing.
    await tester.enterText(find.byType(TextField), 'x' * 16);
    await _settle(tester);
    expect(
      find.text('Keep the name to 15 characters or fewer.'),
      findsOneWidget,
    );
    await _tap(tester, 'Continue');
    expect(find.text('What should we call you?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Ana ');
    await _settle(tester);
    await _continue(tester, times: 5);
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await _tap(tester, 'Start tracking');
    await _tap(tester, 'Go to Home');

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.textContaining(', Ana!'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a second app start skips onboarding', (tester) async {
    usePhoneScreen(tester);
    await _launch(tester, db);
    await _tap(tester, 'Skip');
    await _continue(tester, times: 5);
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await _tap(tester, 'Start tracking');
    await _tap(tester, 'Go to Home');
    expect(find.byType(AppShell), findsOneWidget);

    await closeApp(tester);
    await _launch(tester, db);

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    await closeApp(tester);
  });

  testWidgets('income with a name but no amount shows an error', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await _launch(tester, db);
    await _tap(tester, 'Skip');
    await _continue(tester, times: 5);

    expect(find.text('Amount each month'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Allowance');
    await _tap(tester, 'Start tracking');

    expect(find.text('Enter an amount above zero.'), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(
      await _db(tester, () => db.select(db.categoriesTable).get()),
      isEmpty,
    );
    await closeApp(tester);
  });

  testWidgets('the back button returns to the previous step', (tester) async {
    usePhoneScreen(tester);
    await _launch(tester, db);
    await _tap(tester, 'Skip');
    await _tap(tester, 'Continue');
    expect(find.text('Which currency do you use?'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await _settle(tester);
    expect(find.text('What should we call you?'), findsOneWidget);

    // Step 1 goes back to the tour, on the page the user left (page 1).
    await tester.tap(find.byTooltip('Back'));
    await _settle(tester);
    expect(find.text('Welcome to Trakki'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Add opens the add sheet and is hidden on Settings', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await markOnboardingDone(tester);
    await _launch(tester, db);

    await tester.tap(find.byTooltip('Add transaction'));
    await _settle(tester);
    expect(find.text('Add expense'), findsOneWidget);
    // Tapping the scrim above the sheet closes it.
    await tester.tapAt(const Offset(20, 20));
    await _settle(tester);
    expect(find.text('Add expense'), findsNothing);

    await openSettings(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byTooltip('Add transaction'), findsNothing);

    // The Budget tab, not the "Budget" section on Settings.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Budget'),
      ),
    );
    await _settle(tester);
    expect(find.byTooltip('Add transaction'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('opening the shell creates income rows for this period', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await markOnboardingDone(tester);
    await _db(
      tester,
      () => LocalIncomeSourceRepository(db, clock: _clock, uuid: const Uuid())
          .add(
            name: 'Allowance',
            payModel: PayModel.fixed,
            amount: const Money(500000),
            startsInPeriod: '2026-11',
          ),
    );

    await _launch(tester, db);

    final rows = await _db(tester, () => db.select(db.periodIncomeTable).get());
    expect(rows.single.periodKey, '2026-11');
    expect(rows.single.amountMinor, 500000);
    await closeApp(tester);
  });

  group('system bars', () {
    /// Every bar style in the tree. The innermost one wins on the phone, so
    /// all of them must be the app's style.
    List<SystemUiOverlayStyle> barStyles(WidgetTester tester) => tester
        .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        )
        .map((region) => region.value)
        .toList();

    test('transparent bars, dark icons, no system scrim', () {
      final style = AppSystemBars.styleFor(Brightness.light);
      expect(style.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, Brightness.dark);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarIconBrightness, Brightness.dark);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(AppTheme.light.appBarTheme.systemOverlayStyle, style);
    });

    test('dark theme: the same, with light icons', () {
      final style = AppSystemBars.styleFor(Brightness.dark);
      expect(style.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, Brightness.light);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarIconBrightness, Brightness.light);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(AppTheme.dark.appBarTheme.systemOverlayStyle, style);
    });

    testWidgets('onboarding uses the app style', (tester) async {
      usePhoneScreen(tester);
      await _launch(tester, db);

      expect(barStyles(tester), isNotEmpty);
      expect(
        barStyles(tester),
        everyElement(AppSystemBars.styleFor(Brightness.light)),
      );
      await closeApp(tester);
    });

    testWidgets('the shell, with its app bars, uses the app style', (
      tester,
    ) async {
      usePhoneScreen(tester);
      await markOnboardingDone(tester);
      await _launch(tester, db);

      // Home has no app bar, so check it first, then a tab that has one.
      expect(
        barStyles(tester),
        everyElement(AppSystemBars.styleFor(Brightness.light)),
      );
      await _tap(tester, 'Budget');
      expect(find.byType(AppBar), findsWidgets);
      expect(
        barStyles(tester),
        everyElement(AppSystemBars.styleFor(Brightness.light)),
      );
      await closeApp(tester);
    });
  });
}
