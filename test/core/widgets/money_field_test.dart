import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_theme.dart';
import 'package:trakki/core/widgets/money_field.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';
import 'package:trakki/data/repositories/backup_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

const negative = "Amounts can't be negative.";

void main() {
  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('keeps a typed minus and lets the validator explain', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: MoneyField(
            controller: controller,
            label: 'Amount',
            validator: (t) {
              final r = parseMoney(t ?? '');
              return r.isOk ? null : "Amounts can't be negative.";
            },
          ),
        ),
      ),
    );

    await tester.enterText(field('Amount'), '-');
    await tester.pump();
    expect(controller.text, '-');
    expect(find.text(negative), findsOneWidget);

    // Letters are still filtered out as before.
    await tester.enterText(field('Amount'), '12ab');
    expect(controller.text, '12');
  });

  group('every money field says a negative amount is not allowed', () {
    late AppDatabase db;

    setUp(() => db = testDatabase());
    tearDown(() => db.close());

    final withRate = BudgetSettings.defaults().copyWith(
      defaultDailyRate: () => 50000,
    );

    testWidgets('setup: daily rate', (tester) async {
      await tester.runAsync(() => AppStateRepository(db).setIntroSeen());
      await pumpApp(tester, db);
      await tapText(tester, 'Next'); // dates

      await tester.enterText(field('Daily rate (optional)'), '-500');
      await settle(tester);
      expect(find.text(negative), findsOneWidget);
      await tapText(tester, 'Next');
      // Still on the daily rate step.
      expect(field('Daily rate (optional)'), findsOneWidget);
    });

    testWidgets('settings: commute limit is not saved', (tester) async {
      await tester.runAsync(() => SettingsRepository(db).save(withRate));
      await pumpApp(tester, db);
      await openSettings(tester);
      await tapText(tester, 'Commute');

      await tester.enterText(field('Monthly commute limit'), '-5');
      await settle(tester);
      expect(find.text(negative), findsOneWidget);
      await tapText(tester, 'Save changes');

      final saved = await tester.runAsync(() => SettingsRepository(db).get());
      expect(saved!.maxMonthlyCommuteBudget, 176000);
    });

    testWidgets('month detail: daily rate is not saved', (tester) async {
      await tester.runAsync(() => SettingsRepository(db).save(withRate));
      await pumpApp(tester, db);
      await goToTab(tester, 'Months');
      await tester.tap(find.text('November 2026'));
      await settle(tester);

      await tester.enterText(field('Daily rate'), '-600');
      await settle(tester);
      expect(find.text(negative), findsOneWidget);
      expect(find.text('₱10,000.00'), findsOneWidget); // allowance unchanged

      final months = await tester.runAsync(
        () => MonthRepository(db).watchAll().first,
      );
      expect(months!.first.inputs.dailyRate, 50000);
    });

    testWidgets('entries: amount is not added', (tester) async {
      await tester.runAsync(() => SettingsRepository(db).save(withRate));
      await pumpApp(tester, db);
      await tester.tap(find.byTooltip('Add entry'));
      await settle(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Wants'));
      await settle(tester);

      await tester.enterText(field('Amount'), '-150');
      await settle(tester);
      expect(find.text(negative), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Add entry'));
      await settle(tester);

      expect(find.byType(BottomSheet), findsOneWidget); // still open
      final stored = await tester.runAsync(() => BackupRepository(db).read());
      expect(stored!.entryCount, 0);
    });
  });
}
