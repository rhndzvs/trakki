import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/validators/income_validator.dart';
import 'package:trakki/features/settings/presentation/screens/income_sources_screen.dart';
import 'package:trakki/features/settings/presentation/widgets/income_source_sheet.dart';
import 'package:trakki/features/settings/presentation/widgets/payday_fields.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/app_list_tile.dart';
import 'package:trakki/shared/widgets/inputs/amount_field.dart';
import 'package:trakki/shared/widgets/inputs/app_segmented_control.dart';
import 'package:trakki/shared/widgets/inputs/calculated_field.dart';

import '../../support/app_test_cleanup.dart';
import '../../support/open_settings.dart';
import '../budget/budget_test_harness.dart';

void main() {
  late BudgetHarness h;

  // Today is Nov 20, 2026; with start day 3 the period is Nov 3 - Dec 2
  // (2026-11). A test may move [now] to a later day.
  late DateTime now;
  DateTime clock() => now;

  setUp(() {
    h = BudgetHarness();
    now = budgetNow;
  });

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(clock),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<void> onboardBlank(WidgetTester tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
  }

  /// A tab, or Settings, which is behind Home's profile circle.
  Future<void> goTo(WidgetTester tester, String tab) async {
    if (tab == 'Settings') return openSettings(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  Future<void> openIncome(WidgetTester tester) async {
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Income sources');
  }

  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(BottomSheet), matching: finder);

  Finder button(String label) => find.widgetWithText(AppButton, label).last;

  bool enabled(WidgetTester tester, String label) =>
      tester.widget<AppButton>(button(label)).onPressed != null;

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label));
    await tester.tap(button(label));
    await h.settle(tester);
  }

  Future<void> tapInSheet(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(inSheet(finder));
    await tester.tap(inSheet(finder));
    await h.settle(tester);
  }

  /// Fills in the add sheet (already open) and saves. [monthsBack] taps the
  /// sheet's "Previous period" arrow.
  Future<void> addSource(
    WidgetTester tester, {
    required String name,
    required String amount,
    bool perDay = false,
    int monthsBack = 0,
  }) async {
    await h.type(tester, 'Name', name);
    if (perDay) {
      await tapInSheet(tester, find.text('Per day'));
    }
    await h.type(tester, perDay ? 'Daily rate' : 'Amount each month', amount);
    for (var i = 0; i < monthsBack; i++) {
      await tapInSheet(tester, find.byTooltip('Previous period'));
    }
    await tapButton(tester, 'Save');
  }

  Future<List<PeriodIncomeRow>> incomeRows(WidgetTester tester) =>
      h.run(tester, () => h.db.select(h.db.periodIncomeTable).get());

  Future<Set<String>> keysOf(WidgetTester tester, String sourceName) async {
    final id = await h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get())
          .singleWhere((s) => s.name == sourceName)
          .id,
    );
    return {
      for (final r in await incomeRows(tester))
        if (r.incomeSourceId == id) r.periodKey,
    };
  }

  testWidgets('a source added today never shows in an earlier month', (
    tester,
  ) async {
    await onboardBlank(tester);
    await launch(tester);
    await goTo(tester, 'Budget');
    expect(find.text('No income for this period yet'), findsOneWidget);

    await openIncome(tester);
    expect(find.text(IncomeSourcesScreen.emptyMessage), findsOneWidget);
    expect(find.byTooltip('Add transaction'), findsNothing);
    await tapButton(tester, 'Add income source');
    expect(inSheet(find.text('Nov 3 - Dec 2, 2026')), findsOneWidget);
    expect(find.text(IncomeSourceSheet.startHelper), findsOneWidget);
    await addSource(tester, name: 'Allowance', amount: '5000');
    expect(find.text('Income source added'), findsOneWidget);
    expect(find.text('Fixed amount · Since Nov 3, 2026'), findsOneWidget);
    expect(find.text('₱5,000.00'), findsOneWidget);

    // This month counts it right away.
    await goTo(tester, 'Budget');
    expect(find.text('Allowance'), findsOneWidget);
    expect(find.text('₱5,000.00'), findsWidgets);

    // October: no row, no income, no line.
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);
    expect(find.text('Allowance'), findsNothing);
    expect(find.text('No income in this period'), findsOneWidget);
    expect(await keysOf(tester, 'Allowance'), {'2026-11'});

    // A source that started in October does get its October row.
    await openIncome(tester);
    await tapButton(tester, 'Add income source');
    await addSource(tester, name: 'Stipend', amount: '1000', monthsBack: 1);
    expect(await keysOf(tester, 'Stipend'), {'2026-10', '2026-11'});
    await goTo(tester, 'Budget');
    expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);
    expect(find.text('Stipend'), findsOneWidget);
    expect(find.text('Allowance'), findsNothing);
    await h.close(tester);
  });

  testWidgets(
    'blank start: per-day source, workdays, then a planned category',
    (tester) async {
      await onboardBlank(tester);
      await launch(tester);
      await openIncome(tester);
      await tapButton(tester, 'Add income source');
      await addSource(
        tester,
        name: 'Internship',
        amount: '700',
        perDay: true,
        monthsBack: 2,
      );
      expect(find.text('Per day · Since Sep 3, 2026'), findsOneWidget);
      expect(await keysOf(tester, 'Internship'), {
        '2026-09',
        '2026-10',
        '2026-11',
      });
      expect((await incomeRows(tester)).every((r) => r.units == null), isTrue);
      // No workdays yet: ₱0.00 this period.
      expect(find.text('₱0.00'), findsOneWidget);

      await goTo(tester, 'Budget');
      expect(BudgetHarness.fieldText(tester, 'Workdays'), '');
      expect(BudgetHarness.fieldText(tester, 'Daily rate'), '700.00');
      await h.type(tester, 'Workdays', '20');
      expect(find.text('₱14,000.00'), findsWidgets);

      // A category added in Settings, planned on Budget.
      await goTo(tester, 'Settings');
      await h.tapText(tester, 'Categories');
      await h.tapText(tester, 'Add category');
      await h.type(tester, 'Name', 'Food');
      await tapButton(tester, 'Save');
      await goTo(tester, 'Budget');
      await h.tapText(tester, 'Food');
      await h.type(tester, 'Percent of income', '10');
      await tapButton(tester, 'Save');
      expect(BudgetHarness.tileText('Food', '₱1,400.00'), findsWidgets);
      await h.close(tester);
    },
  );

  testWidgets('paid twice a month: the amount is per payday, and changing '
      'back keeps the monthly total', (tester) async {
    await onboardBlank(tester);
    await h.addAccount(tester, 'GCash', 0);
    await launch(tester);
    await openIncome(tester);
    await tapButton(tester, 'Add income source');
    expect(find.text(PaydayFields.noDateHelper), findsOneWidget);
    await h.type(tester, 'Name', 'Salary');
    await tapInSheet(tester, find.text(PaydayFields.twice));
    expect(BudgetHarness.fieldText(tester, 'First day'), '15');
    expect(BudgetHarness.fieldText(tester, 'Second day'), '30');
    expect(find.text(PaydayFields.lastDayHelper), findsOneWidget);
    await h.type(tester, 'Amount each payday', '7000');
    expect(inSheet(find.text('₱14,000.00')), findsOneWidget);

    // Both could be the last day of February.
    await h.type(tester, 'First day', '29');
    expect(enabled(tester, 'Save'), isFalse);
    expect(
      find.text(
        IncomeSourceSheet.messageFor(IncomeValidationError.paydaysTooClose),
      ),
      findsOneWidget,
    );
    await h.type(tester, 'First day', '32');
    expect(enabled(tester, 'Save'), isFalse);
    await h.type(tester, 'First day', '10');
    await tapInSheet(tester, find.text('GCash'));
    await tapButton(tester, 'Save');
    expect(find.text('₱14,000.00'), findsOneWidget);

    Future<IncomeSourceRow> saved() => h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get()).single,
    );
    var row = await saved();
    expect((row.paydayFirst, row.paydaySecond), (10, 30));
    expect(row.accountId, isNotNull);

    await h.tapText(tester, 'Salary');
    await tapInSheet(tester, find.text(PaydayFields.noDate));
    expect(BudgetHarness.fieldText(tester, 'Amount each month'), '14,000.00');
    expect(find.text(IncomeSourceSheet.newAmountNote), findsOneWidget);
    await tapButton(tester, 'Save');
    row = await saved();
    expect((row.paydayFirst, row.paydaySecond), (null, null));
    expect(find.text('₱14,000.00'), findsOneWidget);
  });

  testWidgets('archive keeps income; restore leaves the gap empty', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester); // Intern template with Internship from Nov.
    final id = await h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get()).single.id,
    );
    await h.run(
      tester,
      () => h.data
          .read(periodIncomeRepositoryProvider)
          .setUnits('2026-11', id, 20),
    );
    await launch(tester);
    await openIncome(tester);
    expect(find.text('₱14,000.00'), findsOneWidget);

    await h.tapText(tester, 'Internship');
    await tapButton(tester, 'Archive');
    expect(find.text(IncomeSourceSheet.archiveQuestion), findsOneWidget);
    await tapButton(tester, 'Archive');
    expect(find.text('Archived'), findsWidgets);
    expect(find.text('1 archived'), findsOneWidget);
    final source = await h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get()).single,
    );
    expect(source.archived, isTrue);
    expect(source.endsInPeriod, '2026-11');

    // This month keeps its income on Budget.
    await goTo(tester, 'Budget');
    expect(find.text('Internship'), findsOneWidget);
    expect(find.text('₱14,000.00'), findsWidgets);

    // Two months later, December and January get no row.
    now = DateTime.utc(2027, 1, 20, 12);
    for (final key in ['2026-12', '2027-01']) {
      await h.run(
        tester,
        () => h.data.read(periodIncomeRepositoryProvider).ensurePeriod(key),
      );
    }
    expect(await keysOf(tester, 'Internship'), {'2026-11'});

    // Restore: active again from January; December stays empty.
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Income sources');
    // The section header, not the "Archived" snackbar from before.
    await tester.tap(find.widgetWithText(AppListTile, 'Archived'));
    await h.settle(tester);
    await tapButton(tester, 'Restore');
    expect(find.text('Internship restored'), findsOneWidget);
    expect(await keysOf(tester, 'Internship'), {'2026-11', '2027-01'});
    final restored = await h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get()).single,
    );
    expect(restored.archived, isFalse);
    expect(restored.startsInPeriod, '2027-01');
    expect(restored.endsInPeriod, isNull);
    await h.close(tester);
  });

  testWidgets('validation keeps Save off; the start never leaves its range', (
    tester,
  ) async {
    await onboardBlank(tester);
    await launch(tester);
    await openIncome(tester);
    await tapButton(tester, 'Add income source');
    expect(enabled(tester, 'Save'), isFalse);

    await h.type(tester, 'Name', 'x');
    await h.type(tester, 'Name', '');
    expect(find.text('Enter a name.'), findsOneWidget);
    await h.type(tester, 'Name', 'a' * 31);
    expect(
      find.text('Keep the name to 30 characters or fewer.'),
      findsOneWidget,
    );
    await h.type(tester, 'Name', 'Allowance');
    expect(enabled(tester, 'Save'), isFalse); // no amount yet

    await h.type(tester, 'Amount each month', '0');
    expect(find.text('Enter an amount greater than 0.'), findsOneWidget);
    expect(enabled(tester, 'Save'), isFalse);
    await h.type(tester, 'Amount each month', '5000');
    expect(enabled(tester, 'Save'), isTrue);

    // Starting in the future can't be picked.
    final next = inSheet(find.byTooltip('Next period'));
    final previous = inSheet(find.byTooltip('Previous period'));
    IconButton arrow(Finder f) => tester.widget<IconButton>(
      find.ancestor(of: f, matching: find.byType(IconButton)),
    );
    expect(arrow(next).onPressed, isNull);
    // 24 periods back is the oldest.
    for (var i = 0; i < 24; i++) {
      await tester.tap(previous);
      await tester.pump();
    }
    await h.settle(tester);
    expect(inSheet(find.text('Nov 3 - Dec 2, 2024')), findsOneWidget);
    expect(arrow(previous).onPressed, isNull);
    expect(enabled(tester, 'Save'), isTrue);

    // Close without saving: nothing was written.
    await tester.tapAt(const Offset(20, 20));
    await h.settle(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(
      await h.run(tester, () => h.db.select(h.db.incomeSourcesTable).get()),
      isEmpty,
    );
    await h.close(tester);
  });

  testWidgets('edit: name only, pay model read-only, no amount field', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await launch(tester);
    await openIncome(tester);

    await h.tapText(tester, 'Internship');
    expect(find.text('Edit income source'), findsOneWidget);
    final kind = tester.widget<CalculatedField>(
      inSheet(find.byType(CalculatedField)),
    );
    expect(kind.label, 'Pay model');
    expect(inSheet(find.text('Per day')), findsOneWidget);
    expect(inSheet(find.byType(AmountField)), findsNothing);
    expect(inSheet(find.byType(AppSegmentedControl<PayModel>)), findsNothing);
    expect(find.text(IncomeSourceSheet.amountNote), findsOneWidget);

    await h.type(tester, 'Name', '');
    expect(enabled(tester, 'Save'), isFalse);
    await h.type(tester, 'Name', 'Day job');
    await tapButton(tester, 'Save');
    expect(find.text('Saved changes'), findsOneWidget);
    expect(find.text('Day job'), findsOneWidget);
    final row = await h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get()).single,
    );
    expect(row.name, 'Day job');
    expect(row.payModel, 'per_day');
    expect(row.amountMinor, 70000);
    await h.close(tester);
  });

  testWidgets('a start day change keeps this month\'s income', (tester) async {
    h.useTallPhone(tester);
    // The Intern plan goes into 2026-11 (onboarded on Nov 20).
    await h.onboard(tester, income: null);
    // Dec 16 with start day 3: today's period is 2026-12 (Dec 3 - Jan 2),
    // and a source added today starts there.
    now = DateTime.utc(2026, 12, 16, 12);
    final today = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        clockProvider.overrideWithValue(clock),
      ],
    );
    addTearDown(today.dispose);
    await h.run(
      tester,
      () => today
          .read(incomeActionsProvider)
          .add(
            const IncomeSourceDraft(
              name: 'Allowance',
              payModel: PayModel.fixed,
              amount: Money(1400000),
              startsInPeriod: '2026-12',
            ),
          ),
    );
    await launch(tester);

    // Day 20: Dec 16 now falls in 2026-11 (Nov 20 - Dec 19).
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Month starts on');
    await h.type(tester, 'Day of the month', '20');
    await tapButton(tester, 'Save');
    expect(find.text('Day 20'), findsOneWidget);

    await goTo(tester, 'Budget');
    expect(find.text('Nov 20 - Dec 19, 2026'), findsOneWidget);
    expect(find.text('Allowance'), findsWidgets);
    expect(find.text('No income for this period yet'), findsNothing);
    expect(find.textContaining('over your income'), findsNothing);
    final source = await h.run(
      tester,
      () => h.db.select(h.db.incomeSourcesTable).getSingle(),
    );
    expect(source.startsInPeriod, '2026-11');
    await h.close(tester);
  });
}
