import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/income/presentation/widgets/payday_card.dart';
import 'package:trakki/features/onboarding/presentation/widgets/accounts_step.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/cards/app_card.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';
import 'package:trakki/shared/widgets/inputs/account_picker.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';
import 'package:trakki/shared/widgets/inputs/calculated_field.dart';
import 'package:trakki/shared/widgets/inputs/payday_fields.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';

import '../../data/test_harness.dart';
import '../../support/app_fonts.dart';
import '../../support/app_test_cleanup.dart';

const String _later = "I'll add it later";
const String _tooClose =
    'Pick two different days. The first must be 27 or earlier.';

/// Setup step 5 (accounts), and the payday and account on step 6.
void main() {
  late AppDatabase db;
  late DateTime now;

  setUpAll(loadAppFonts);

  setUp(() {
    // Midday UTC, so the phone's local day is Nov 15 in any time zone.
    now = DateTime.utc(2026, 11, 15, 12);
    db = openTestDatabase();
    closeDatabaseOnTearDown(db);
  });

  void useScreen(
    WidgetTester tester, {
    Size size = const Size(360, 780),
    double scale = 1,
    Brightness phone = Brightness.light,
  }) {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher
      ..textScaleFactorTestValue = scale
      ..platformBrightnessTestValue = phone
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await settleDatabase(tester);
  }

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.last);
    await tester.pump();
    await tester.tap(finder.last);
    await settleDatabase(tester);
  }

  Future<void> tap(WidgetTester tester, String text) =>
      tapOn(tester, find.text(text));

  Finder button(String label) => find.widgetWithText(AppButton, label);
  Finder row(String name) => find.widgetWithText(AppCard, name);

  Future<void> openAccounts(WidgetTester tester) async {
    await launch(tester);
    await tap(tester, 'Skip');
    for (var i = 0; i < 4; i++) {
      await tap(tester, 'Continue');
    }
    expect(find.text('Where is your money?'), findsOneWidget);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settleDatabase(tester);
  }

  /// The name and amount fields of the open sheet.
  Finder field(int index) => find
      .descendant(
        of: find.byType(AppSheetBody),
        matching: find.byType(TextField),
      )
      .at(index);

  bool saveEnabled(WidgetTester tester) =>
      tester.widget<AppButton>(button('Save')).onPressed != null;

  Future<void> addAccount(
    WidgetTester tester,
    String name,
    String amount, {
    IconData? icon,
  }) async {
    await tap(tester, 'Add account');
    await tester.enterText(field(0), name);
    await tester.enterText(field(1), amount);
    if (icon != null) {
      await tapOn(tester, find.byIcon(icon));
    }
    await tester.pump();
    await tapOn(tester, button('Save'));
    expect(find.byType(AppSheetBody), findsNothing);
  }

  Money? total(WidgetTester tester) {
    final text = find.descendant(
      of: find.byType(AccountsTotal),
      matching: find.byType(MoneyText),
    );
    return text.evaluate().isEmpty
        ? null
        : tester.widget<MoneyText>(text).money;
  }

  bool chipSelected(WidgetTester tester, String label) => tester
      .widget<AppChoiceChip>(find.widgetWithText(AppChoiceChip, label))
      .selected;

  Future<List<AccountRow>> accounts(WidgetTester tester) async =>
      (await tester.runAsync(
        () => (db.select(
          db.accountsTable,
        )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get(),
      ))!;

  Future<List<IncomeSourceRow>> sources(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.incomeSourcesTable).get()))!;

  testWidgets('starts with Cash at zero; accounts can be added, changed, and '
      'removed, and nothing is saved yet', (tester) async {
    useScreen(tester);
    await openAccounts(tester);
    expect(find.text('Type how much is in each one.'), findsOneWidget);
    expect(find.byType(AppCard), findsOneWidget);
    expect(row('Cash'), findsOneWidget);
    expect(find.byIcon(AppIcons.money), findsOneWidget);
    expect(total(tester), Money.zero);

    // A zero is an empty field, and leaving it alone is fine.
    await tapOn(tester, row('Cash'));
    expect(find.text('Edit account'), findsOneWidget);
    expect(tester.widget<TextField>(field(1)).controller!.text, isEmpty);
    expect(saveEnabled(tester), isTrue);
    await tester.enterText(field(1), '500');
    await tester.pump();
    await tapOn(tester, button('Save'));
    expect(total(tester), const Money(50000));

    await addAccount(tester, ' GCash ', '1200', icon: AppIcons.deviceMobile);
    expect(find.byIcon(AppIcons.deviceMobile), findsOneWidget);
    await addAccount(tester, 'BPI', '0', icon: AppIcons.bank);
    expect(total(tester), const Money(170000));

    await tapOn(tester, row('GCash'));
    expect(tester.widget<TextField>(field(1)).controller!.text, '1,200.00');
    await tester.enterText(field(0), 'Maya');
    await tester.pump();
    await tapOn(tester, button('Save'));
    expect(row('GCash'), findsNothing);
    expect(row('Maya'), findsOneWidget);
    expect(total(tester), const Money(170000));

    await tapOn(tester, row('Cash'));
    await tapOn(tester, button('Remove'));
    expect(row('Cash'), findsNothing);
    expect(total(tester), const Money(120000));

    // Continue and Back keep the list, and save nothing.
    await tap(tester, 'Continue');
    await back(tester);
    expect(row('Maya'), findsOneWidget);
    expect(total(tester), const Money(120000));
    expect(await accounts(tester), isEmpty);
  });

  testWidgets('the sheet follows the account rules, and closing it changes '
      'nothing', (tester) async {
    useScreen(tester);
    await openAccounts(tester);
    await tap(tester, 'Add account');
    expect(button('Remove'), findsNothing);
    expect(saveEnabled(tester), isFalse);

    await tester.enterText(field(1), '0');
    await tester.enterText(field(0), 'x' * 31);
    await settleDatabase(tester);
    expect(
      find.text('Keep the name to 30 characters or fewer.'),
      findsOneWidget,
    );
    expect(saveEnabled(tester), isFalse);
    await tester.enterText(field(0), 'x' * 30);
    await settleDatabase(tester);
    expect(saveEnabled(tester), isTrue);
    await tester.enterText(field(1), '');
    await settleDatabase(tester);
    expect(find.text('Enter an amount of 0 or more.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);

    // Back closes only the sheet.
    await back(tester);
    expect(find.byType(AppSheetBody), findsNothing);
    expect(find.text('Where is your money?'), findsOneWidget);
    expect(find.byType(AppCard), findsOneWidget);
  });

  testWidgets('the sheet covers Continue', (tester) async {
    useScreen(tester);
    await openAccounts(tester);
    final place = tester.getCenter(button('Continue'));
    await tap(tester, 'Add account');
    await tester.tapAt(place);
    await settleDatabase(tester);
    expect(find.text('Where is your money?'), findsOneWidget);
  });

  testWidgets('amounts use the chosen currency', (tester) async {
    useScreen(tester);
    await launch(tester);
    await tap(tester, 'Skip');
    await tap(tester, 'Continue');
    await tap(tester, 'US Dollar');
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'Continue');
    }
    expect(find.text(r'$0.00'), findsNWidgets(2));
  });

  testWidgets('without accounts there is no total and no "Goes to", and '
      'setup still finishes', (tester) async {
    useScreen(tester);
    await openAccounts(tester);
    await tapOn(tester, row('Cash'));
    await tapOn(tester, button('Remove'));
    expect(total(tester), isNull);

    await tap(tester, 'Continue');
    expect(find.byType(AccountPicker), findsNothing);
    await tap(tester, _later);
    await tap(tester, 'Go to Home');
    expect(await accounts(tester), isEmpty);
    expect(find.byType(BalanceCard), findsNothing);
  });

  testWidgets('removing the account the pay goes to sets it back to None', (
    tester,
  ) async {
    useScreen(tester);
    await openAccounts(tester);
    await addAccount(tester, 'GCash', '10');
    await tap(tester, 'Continue');
    expect(chipSelected(tester, 'None'), isTrue);
    await tap(tester, 'GCash');
    expect(chipSelected(tester, 'GCash'), isTrue);

    // Another one removed keeps it.
    await back(tester);
    await tapOn(tester, row('Cash'));
    await tapOn(tester, button('Remove'));
    await tap(tester, 'Continue');
    expect(chipSelected(tester, 'GCash'), isTrue);

    await back(tester);
    await addAccount(tester, 'BPI', '0');
    await tapOn(tester, row('GCash'));
    await tapOn(tester, button('Remove'));
    await tap(tester, 'Continue');
    expect(chipSelected(tester, 'None'), isTrue);
    expect(find.text('GCash'), findsNothing);
  });

  testWidgets('a salary paid today: Home shows the typed total and no card, '
      'until the next payday', (tester) async {
    useScreen(tester, size: const Size(360, 3000));
    await openAccounts(tester);
    await addAccount(tester, 'GCash', '500');
    await tapOn(tester, row('Cash'));
    await tester.enterText(field(1), '20');
    await tester.pump();
    await tapOn(tester, button('Save'));
    await tap(tester, 'Continue');

    await tap(tester, PaydayFields.twice); // the 15th (today) and the 30th
    expect(find.text('Amount each payday'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '7000');
    await settleDatabase(tester);
    expect(
      tester.widget<CalculatedField>(find.byType(CalculatedField)).value,
      const Money(1400000),
    );
    await tap(tester, 'GCash');
    await tap(tester, 'Start tracking');
    await tap(tester, 'Go to Home');

    final saved = await accounts(tester);
    expect(saved.map((a) => (a.name, a.openingAmountMinor)), [
      ('Cash', 2000),
      ('GCash', 50000),
    ]);
    final source = (await sources(tester)).single;
    expect((source.paydayFirst, source.paydaySecond), (15, 30));
    expect(source.accountId, saved.last.id);

    Money? balance() =>
        tester.widget<BalanceCard>(find.byType(BalanceCard)).balance.total;
    expect(find.byType(PaydayCard), findsNothing);
    expect(balance(), const Money(52000));

    now = DateTime.utc(2026, 11, 29, 12);
    await launch(tester);
    expect(find.byType(PaydayCard), findsNothing);

    now = DateTime.utc(2026, 11, 30, 12);
    await launch(tester);
    expect(find.byType(PaydayCard), findsOneWidget);
    expect(find.text('Payday Nov 30, 2026'), findsOneWidget);
    // One tap: the amount was typed before this payday.
    await tapOn(tester, button('Received'));
    expect(find.byType(AppSheetBody), findsNothing);
    expect(balance(), const Money(752000));
  });

  testWidgets('a wrong payday saves nothing, and "$_later" ignores it but '
      'keeps the accounts', (tester) async {
    useScreen(tester);
    await openAccounts(tester);
    await tap(tester, 'Continue');
    await tap(tester, PaydayFields.twice);
    await tester.enterText(find.byType(TextField).at(1), '28');
    await tester.enterText(find.byType(TextField).last, '7000');
    await settleDatabase(tester);
    expect(find.text(_tooClose), findsOneWidget);
    await tap(tester, 'Start tracking');
    expect(find.text('Add your income'), findsOneWidget);
    expect(await accounts(tester), isEmpty);

    // Coming back starts from the last valid days, so it can be saved.
    await back(tester);
    await tap(tester, 'Continue');
    expect(find.text(_tooClose), findsNothing);
    await tester.enterText(find.byType(TextField).at(1), '28');
    await settleDatabase(tester);

    await tap(tester, _later);
    await tap(tester, 'Go to Home');
    expect(await sources(tester), isEmpty);
    expect((await accounts(tester)).single.name, 'Cash');
    expect(find.byType(BalanceCard), findsOneWidget);
    expect(find.byType(PaydayCard), findsNothing);
  });

  for (final phone in Brightness.values) {
    testWidgets('320 x 568 at 2x text, ${phone.name}: rows, sheet, total, and '
        'payday errors fit', (tester) async {
      useScreen(tester, size: const Size(320, 568), scale: 2, phone: phone);
      const keyboard = 250.0;
      const screen = Rect.fromLTWH(0, 0, 320, 568);
      void expectInside(Finder finder, Rect area) {
        final rect = tester.getRect(finder);
        expect(
          rect.left >= area.left &&
              rect.top >= area.top &&
              rect.right <= area.right &&
              rect.bottom <= area.bottom,
          isTrue,
          reason: '$finder: $rect is not inside $area',
        );
      }

      await openAccounts(tester);
      final place = tester.getRect(button('Continue'));

      // The sheet's amount and Save stay above the keyboard.
      await tap(tester, 'Add account');
      await tester.ensureVisible(field(1));
      await tester.pump();
      await tester.tap(field(1));
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard * 3);
      await settleDatabase(tester);
      final above = Rect.fromLTRB(0, 0, screen.width, screen.height - keyboard);
      expectInside(button('Save'), above);
      expectInside(
        find.descendant(of: field(1), matching: find.byType(EditableText)),
        Rect.fromLTRB(0, 0, screen.width, tester.getRect(button('Save')).top),
      );
      expect(tester.takeException(), isNull);
      await tester.enterText(field(1), '999999999999.99');
      await tester.enterText(field(0), 'Savings account at the bank');
      tester.view.viewInsets = FakeViewPadding.zero;
      await settleDatabase(tester);
      await tapOn(tester, button('Save'));
      for (var i = 0; i < 4; i++) {
        await addAccount(tester, 'Account $i', '1000');
      }

      // Many rows scroll under a total and a button that stay in place.
      expect(tester.getRect(button('Continue')), place);
      expectInside(find.byType(AccountsTotal), screen);
      for (final element
          in find
              .descendant(
                of: find.byType(AccountsTotal),
                matching: find.byType(RichText),
              )
              .evaluate()) {
        final paragraph = element.renderObject! as RenderParagraph;
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      expect(
        tester.getRect(find.byType(SingleChildScrollView)).height,
        greaterThan(150),
      );
      expect(tester.takeException(), isNull);

      // A payday error comes into view on every try.
      await tap(tester, 'Continue');
      await tap(tester, PaydayFields.twice);
      await tester.enterText(find.byType(TextField).at(1), '28');
      await settleDatabase(tester);
      final scroll = find.byType(SingleChildScrollView);
      for (final drag in [2000.0, -4000.0]) {
        await tester.drag(scroll, Offset(0, drag));
        await settleDatabase(tester);
        await tester.tap(button('Start tracking'));
        await settleDatabase(tester);
        expectInside(find.text(_tooClose), tester.getRect(scroll));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
