import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';
import 'package:trakki/features/month_detail/presentation/entry_tile.dart';

import 'helpers/app_harness.dart';
import 'helpers/test_database.dart';

/// Whole-app checks from DESIGN.md: large system text must not clip, tap
/// targets are at least 48 × 48 and labelled, and text keeps its contrast.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  // Realistic data with every warning showing: commute over budget, Family
  // Support over budget and Wants near its limit.
  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    await SettingsRepository(
      db,
    ).save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000));
    final nov = (await MonthRepository(db).watchAll().first).first;
    await MonthRepository(db)
        .updateInputs(nov.id, nov.inputs.copyWith(onsiteDays: 10));
    Future<void> add(BudgetCategory c, int amount, String note) =>
        EntryRepository(db).add(
          nov.id,
          Entry(
            category: c,
            date: DateTime(2026, 11, 5),
            note: note,
            amount: amount,
          ),
        );
    await add(BudgetCategory.savings, 300000, 'Bank deposit');
    await add(BudgetCategory.wants, 160000, 'Concert ticket and snacks after');
    await add(BudgetCategory.familySupport, 300000, 'Allowance for Mom');
  });

  /// Scrolls the screen's main list from top to bottom so every part of it
  /// is laid out. Any overflow fails the test.
  Future<void> scrollThrough(WidgetTester tester) async {
    for (var i = 0; i < 25; i++) {
      await tester.dragFrom(const Offset(200, 500), const Offset(0, -300));
      await tester.pumpAndSettle();
    }
  }

  Future<void> openNovember(WidgetTester tester) async {
    await goToTab(tester, 'Months');
    await tester.tap(find.text('November 2026'));
    await settle(tester);
  }

  group('at twice the normal text size, nothing overflows', () {
    const scale = 2.0;

    testWidgets('intro slides', (tester) async {
      await pumpApp(tester, db, textScale: scale);
      for (var i = 0; i < 3; i++) {
        await scrollThrough(tester);
        if (i < 2) await tapText(tester, 'Next');
      }
      expect(find.text('Get started'), findsOneWidget);
    });

    testWidgets('every setup step and the welcome screen', (tester) async {
      await pumpApp(tester, db, textScale: scale);
      await skipIntro(tester);
      for (var step = 1; step <= 5; step++) {
        await scrollThrough(tester);
        await (step < 5
            ? tapSetupNext(tester)
            : tapText(tester, 'Start planning'));
      }
      expect(find.text("You're all set!"), findsOneWidget);
      await scrollThrough(tester);
    });

    testWidgets('dashboard with data', (tester) async {
      await seed(tester);
      await pumpApp(tester, db, textScale: scale);
      // The KPI cards stack, so their labels get the full width. The alert
      // banner is above them, so scroll them into view first.
      await tester.scrollUntilVisible(find.text('Total Savings'), 200);
      final commute = tester.getRect(find.text('Total Commute Expenses'));
      final savings = tester.getRect(find.text('Total Savings'));
      expect(savings.top, greaterThan(commute.bottom));
      await scrollThrough(tester);
    });

    testWidgets('dashboard empty states', (tester) async {
      await tester.runAsync(
        () => SettingsRepository(db).save(BudgetSettings.defaults()),
      );
      await pumpApp(tester, db, textScale: scale);
      await scrollThrough(tester);
    });

    testWidgets('months', (tester) async {
      await seed(tester);
      await pumpApp(tester, db, textScale: scale);
      await goToTab(tester, 'Months');
      await scrollThrough(tester);
    });

    testWidgets('month detail with warnings and entries', (tester) async {
      await seed(tester);
      await pumpApp(tester, db, textScale: scale);
      await openNovember(tester);
      // Entry amounts sit under the note, leaving the note the full width.
      final note = find.text('Allowance for Mom');
      await tester.ensureVisible(note);
      await tester.pumpAndSettle();
      final amount = find.descendant(
        of: find.ancestor(of: note, matching: find.byType(EntryTile)),
        matching: find.text('₱3,000.00'),
      );
      expect(tester.getRect(amount).left, tester.getRect(note).left);
      expect(tester.getRect(amount).top, greaterThan(tester.getRect(note).top));
      await scrollThrough(tester);
    });

    testWidgets('add entry sheet', (tester) async {
      await seed(tester);
      await pumpApp(tester, db, textScale: scale);
      await openNovember(tester);
      final add = find.text('Add Wants');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text('Add entry'), findsOneWidget);
    });

    testWidgets('settings, backup and reset', (tester) async {
      await seed(tester);
      await pumpApp(tester, db, textScale: scale);
      await openSettings(tester);
      await scrollThrough(tester);
      final reset = find.text('Reset all data');
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await settle(tester);
      expect(find.text('Delete all data?'), findsOneWidget);
    });
  });

  group('tap targets, labels and contrast', () {
    Future<void> checkGuidelines(WidgetTester tester) async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    testWidgets('intro, each setup step, and welcome', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, db, height: 4000);
      await checkGuidelines(tester);
      await skipIntro(tester);
      for (var step = 1; step <= 5; step++) {
        await checkGuidelines(tester);
        await (step < 5
            ? tapSetupNext(tester)
            : tapText(tester, 'Start planning'));
      }
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('dashboard', (tester) async {
      final semantics = tester.ensureSemantics();
      await seed(tester);
      await pumpApp(tester, db, height: 4000);
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('months', (tester) async {
      final semantics = tester.ensureSemantics();
      await seed(tester);
      await pumpApp(tester, db);
      await goToTab(tester, 'Months');
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('month detail', (tester) async {
      final semantics = tester.ensureSemantics();
      await seed(tester);
      // Tall enough to show the whole month without scrolling: the
      // guidelines measure only the visible part of a half-scrolled button.
      await pumpApp(tester, db, height: 4000);
      await openNovember(tester);
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('settings', (tester) async {
      final semantics = tester.ensureSemantics();
      await seed(tester);
      await pumpApp(tester, db, height: 4000);
      await openSettings(tester);
      await checkGuidelines(tester);
      semantics.dispose();
    });
  });

  testWidgets('on a wide screen, content stays in a 600-wide column', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(tester, db, width: 1280);
    final card = tester.getRect(
      find.ancestor(
        of: find.text('Total Internship Allowance'),
        matching: find.byType(Card),
      ),
    );
    expect(card.width, lessThanOrEqualTo(600 - 2 * 16 + 0.5));
    expect(card.center.dx, closeTo(640, 1));
  });
}
