import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/transaction_tile.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

void main() {
  late BudgetHarness h;

  setUp(() => h = BudgetHarness());

  // Today is Nov 20, 2026; with start day 3 the period is Nov 3 - Dec 2.

  /// Intern template, ₱700 × 20 workdays = ₱14,000.00 this period. Then the
  /// whole app, on the Overview tab.
  Future<void> launch(WidgetTester tester, {bool workdays = true}) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    if (workdays) {
      final source = await h.run(
        tester,
        () async => (await h.db.select(h.db.incomeSourcesTable).get()).single,
      );
      await h.run(
        tester,
        () => h.data
            .read(periodIncomeRepositoryProvider)
            .setUnits('2026-11', source.id, 20),
      );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<void> goTo(WidgetTester tester, String tab) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  Finder chip(String label) => find.widgetWithText(AppChoiceChip, label);

  /// Taps the last match: with the sheet open over Activity, the sheet's
  /// chip is built after the filter bar's chip of the same name. The filter
  /// row scrolls sideways, so a chip can start off screen.
  Future<void> tapChip(WidgetTester tester, Finder chips) async {
    final chip = chips.last;
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
  }

  Finder button(String label) => find.widgetWithText(AppButton, label).last;

  bool saveEnabled(WidgetTester tester) =>
      tester.widget<AppButton>(button('Save')).onPressed != null;

  /// Opens the add sheet, fills it in, and saves.
  Future<void> addThroughSheet(
    WidgetTester tester, {
    required String amount,
    String? category,
    bool income = false,
    String? note,
  }) async {
    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    await h.type(tester, 'Amount', amount);
    if (income) {
      await h.tapText(tester, 'Income');
    }
    if (category != null) {
      await tapChip(tester, chip(category));
      await h.settle(tester);
    }
    if (note != null) {
      await h.type(tester, 'Note (optional)', note);
    }
    await tester.tap(button('Save'));
    await h.settle(tester);
  }

  /// Seeds a transaction before the screen is open (one write per run).
  Future<void> seed(
    WidgetTester tester, {
    required int minor,
    required DateTime on,
    String? category,
    String? note,
  }) async {
    final categoryId = category == null
        ? null
        : await h.categoryId(tester, category);
    await h.run(
      tester,
      () => h.data
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              type: category == null
                  ? TransactionType.income
                  : TransactionType.expense,
              amount: Money(minor),
              occurredOn: on,
              categoryId: categoryId,
              note: note,
            ),
          ),
    );
  }

  Finder tileText(String category, String text) =>
      BudgetHarness.tileText(category, text);

  testWidgets('expenses move Wants through near limit, at limit, and over', (
    tester,
  ) async {
    await launch(tester);

    await addThroughSheet(tester, amount: '2520', category: 'Wants');
    expect(find.text('Added'), findsOneWidget);
    await goTo(tester, 'Budget');
    expect(tileText('Wants', '90% used'), findsOneWidget);
    expect(tileText('Wants', '₱2,520.00'), findsOneWidget); // spent
    expect(tileText('Wants', '₱280.00'), findsOneWidget); // left

    await addThroughSheet(tester, amount: '280', category: 'Wants');
    expect(tileText('Wants', 'Used all of it'), findsOneWidget);

    await addThroughSheet(tester, amount: '0.01', category: 'Wants');
    expect(tileText('Wants', 'Over by ₱0.01'), findsOneWidget);

    await goTo(tester, 'Activity');
    expect(find.byType(TransactionTile), findsNWidgets(3));
    expect(find.text('-₱2,520.00'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('a savings deposit moves Savings and never warns', (
    tester,
  ) async {
    await launch(tester);

    await addThroughSheet(tester, amount: '1000', category: 'Savings');
    await goTo(tester, 'Budget');
    expect(tileText('Savings', '₱4,240.00 to go'), findsOneWidget);

    // Far past the target: good news, never "over".
    await addThroughSheet(tester, amount: '9000', category: 'Savings');
    expect(tileText('Savings', 'Target reached'), findsOneWidget);
    expect(tileText('Savings', 'Over by'), findsNothing);
    expect(find.textContaining('Over by'), findsNothing);
    await h.close(tester);
  });

  testWidgets('a savings deposit reads as a plus on Activity, also when '
      'archived, and is stored as before', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final on = DateTime.utc(2026, 11, 10);
    await seed(tester, minor: 50000, on: on, category: 'Savings');
    await seed(tester, minor: 25000, on: on, category: 'Wants');
    await launch(tester, workdays: false);
    await goTo(tester, 'Activity');

    void expectAmounts() {
      expect(find.text('+₱500.00'), findsOneWidget);
      expect(find.text('-₱500.00'), findsNothing);
      expect(find.text('-₱250.00'), findsOneWidget);
      // The totals have no sign, and saving is still not spending.
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('₱500.00'), findsOneWidget);
      expect(find.text('₱250.00'), findsOneWidget);
    }

    expectAmounts();
    final savings = await h.categoryId(tester, 'Savings');
    await h.run(
      tester,
      () => h.data.read(categoryRepositoryProvider).archive(savings),
    );
    await h.settle(tester);
    expectAmounts();

    final rows = await h.run(
      tester,
      () => h.db.select(h.db.transactionsTable).get(),
    );
    final deposit = rows.singleWhere((r) => r.categoryId == savings);
    expect(deposit.type, 'expense');
    expect(deposit.amountMinor, 50000);
    await h.close(tester);
  });

  testWidgets('the sheet says "Add to savings" for a savings category', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    expect(find.text('Add expense'), findsOneWidget);
    await tapChip(tester, chip('Savings'));
    await h.settle(tester);
    expect(find.text('Add to savings'), findsOneWidget);
    await h.tapText(tester, 'Income');
    expect(find.text('Add income'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('income raises total income and unallocated on Budget', (
    tester,
  ) async {
    await launch(tester);

    await addThroughSheet(tester, amount: '1000', income: true);
    await goTo(tester, 'Budget');
    // ₱15,000: Commute ₱1,760 + 80% (₱12,000) = ₱13,760, leaving ₱1,240.
    expect(find.text('₱15,000.00'), findsWidgets);
    expect(find.text('₱1,240.00'), findsOneWidget);
    expect(find.text('One-off income'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('edit changes amount and category; delete puts it back', (
    tester,
  ) async {
    await launch(tester);
    await addThroughSheet(tester, amount: '500', category: 'Wants');

    await goTo(tester, 'Activity');
    await tester.tap(find.byType(TransactionTile));
    await h.settle(tester);
    expect(find.text('Edit expense'), findsOneWidget);
    expect(BudgetHarness.fieldText(tester, 'Amount'), '500.00');
    await h.type(tester, 'Amount', '700');
    await tapChip(tester, chip('Family Support'));
    await h.settle(tester);
    await tester.tap(button('Save'));
    await h.settle(tester);
    expect(find.text('Saved changes'), findsOneWidget);
    expect(find.text('-₱700.00'), findsOneWidget);
    expect(find.text('Family Support'), findsWidgets);

    await goTo(tester, 'Budget');
    expect(tileText('Family Support', '₱700.00'), findsOneWidget);
    expect(tileText('Wants', 'On track'), findsOneWidget);

    await goTo(tester, 'Activity');
    await tester.tap(find.byType(TransactionTile));
    await h.settle(tester);
    await tester.tap(button('Delete'));
    await h.settle(tester);
    expect(
      find.text("Delete this transaction? This can't be undone."),
      findsOneWidget,
    );
    // "Keep it" backs out without deleting.
    await tester.tap(button('Keep it'));
    await h.settle(tester);
    await tester.tap(button('Delete'));
    await h.settle(tester);
    await tester.tap(button('Delete'));
    await h.settle(tester);
    expect(find.text('Deleted'), findsOneWidget);
    expect(find.byType(TransactionTile), findsNothing);
    expect(find.text('Nothing logged yet'), findsOneWidget);
    final rows = await h.run(
      tester,
      () => h.db.select(h.db.transactionsTable).get(),
    );
    expect(rows.single.deletedAt, isNotNull);

    await goTo(tester, 'Budget');
    expect(tileText('Family Support', '₱700.00'), findsNothing);
    await h.close(tester);
  });

  testWidgets('invalid input disables Save and writes nothing', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    expect(saveEnabled(tester), isFalse);

    await h.type(tester, 'Amount', '0');
    expect(find.text('Enter an amount greater than 0.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
    await h.type(tester, 'Amount', '');
    expect(find.text('Enter an amount greater than 0.'), findsOneWidget);

    await h.type(tester, 'Amount', '50');
    // An expense needs a category.
    expect(find.text('Choose a category.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
    await tapChip(tester, chip('Wants'));
    await h.settle(tester);
    expect(saveEnabled(tester), isTrue);

    await h.type(tester, 'Note (optional)', 'a' * 201);
    expect(
      find.text('Keep the note to 200 characters or fewer.'),
      findsOneWidget,
    );
    expect(saveEnabled(tester), isFalse);
    await h.type(tester, 'Note (optional)', 'a' * 200);
    expect(saveEnabled(tester), isTrue);

    // Rate × quantity categories are not offered.
    expect(chip('Commute'), findsNothing);

    // The date picker stops at today.
    await h.tapText(tester, 'Nov 20, 2026');
    final dialog = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(dialog.lastDate, DateTime(2026, 11, 20));
    await h.tapText(tester, 'Cancel');

    final rows = await h.run(
      tester,
      () => h.db.select(h.db.transactionsTable).get(),
    );
    expect(rows, isEmpty);
    await h.close(tester);
  });

  testWidgets('archived categories are not offered', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data.read(categoryRepositoryProvider).archive(wants),
    );
    await launch(tester, workdays: false);

    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    expect(chip('Wants'), findsNothing);
    expect(chip('Savings'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('no usable categories shows the empty state in the sheet', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final commute = await h.categoryId(tester, 'Commute');
    await launch(tester, workdays: false);
    // Archive everything except Commute (rate × quantity, never offered).
    for (final name in ['Savings', 'Wants', 'Family Support']) {
      final id = await h.categoryId(tester, name);
      await h.run(
        tester,
        () => h.data.read(categoryRepositoryProvider).archive(id),
      );
      await h.settle(tester);
    }
    expect(commute, isNotEmpty);

    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    expect(
      find.text('No categories to spend from yet. Add one in Settings.'),
      findsOneWidget,
    );
    // Income still works.
    await h.tapText(tester, 'Income');
    expect(find.textContaining('No categories to spend'), findsNothing);
    await h.close(tester);
  });

  testWidgets('Activity groups by day, filters, and resets the filter', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await seed(
      tester,
      minor: 30000,
      on: DateTime.utc(2026, 11, 3),
      category: 'Family Support',
    );
    await seed(
      tester,
      minor: 15000,
      on: DateTime.utc(2026, 11, 5),
      category: 'Wants',
      note: 'Coffee',
    );
    await seed(
      tester,
      minor: 25000,
      on: DateTime.utc(2026, 11, 10),
      category: 'Wants',
      note: 'Lunch',
    );
    await seed(tester, minor: 50000, on: DateTime.utc(2026, 11, 10));
    // The fixed clock gives every row the same created_at, so the order
    // within a day would fall to the ids. Log the income a second later,
    // as on a real phone, so "entered last" is a stored fact.
    await h.run(
      tester,
      () => h.db.customStatement(
        "UPDATE transactions SET created_at = '2026-11-20T12:00:01.000Z' "
        "WHERE type = 'income'",
      ),
    );
    await launch(tester, workdays: false);
    await goTo(tester, 'Activity');

    // Newest day first, top to bottom.
    final tops = [
      for (final day in ['Nov 10, 2026', 'Nov 5, 2026', 'Nov 3, 2026'])
        tester.getTopLeft(find.text(day)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    // Within Nov 10, the income was entered last, so it is listed first.
    expect(
      tester.getTopLeft(find.text('+₱500.00')).dy,
      lessThan(tester.getTopLeft(find.text('Lunch')).dy),
    );
    // Spent leaves income out.
    expect(find.text('₱700.00'), findsOneWidget); // spent
    expect(find.text('₱500.00'), findsOneWidget); // income

    await tapChip(tester, chip('Income'));
    await h.settle(tester);
    expect(find.byType(TransactionTile), findsOneWidget);
    expect(find.text('+₱500.00'), findsOneWidget);

    await tapChip(tester, chip('Wants'));
    await h.settle(tester);
    expect(find.byType(TransactionTile), findsNWidgets(2));
    expect(find.text('Coffee'), findsOneWidget);

    // Commute is rate × quantity: no chip for it.
    expect(chip('Commute'), findsNothing);

    // Going to another period and back resets the filter to All.
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    await tester.tap(find.byTooltip('Next period'));
    await h.settle(tester);
    expect(tester.widget<AppChoiceChip>(chip('All')).selected, isTrue);
    expect(find.byType(TransactionTile), findsNWidgets(4));
    await h.close(tester);
  });

  testWidgets('a filter with no matches has its own empty state', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await seed(
      tester,
      minor: 15000,
      on: DateTime.utc(2026, 11, 5),
      category: 'Wants',
    );
    await launch(tester, workdays: false);
    await goTo(tester, 'Activity');

    await tapChip(tester, chip('Income'));
    await h.settle(tester);
    expect(find.text('Nothing here for this filter.'), findsOneWidget);
    await h.tapText(tester, 'Show all');
    expect(find.byType(TransactionTile), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('a transaction in the previous period shows only there', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await seed(
      tester,
      minor: 12300,
      on: DateTime.utc(2026, 11, 2), // the last day of Oct 3 - Nov 2
      category: 'Wants',
      note: 'Old snack',
    );
    await launch(tester, workdays: false);
    await goTo(tester, 'Activity');
    expect(find.text('Old snack'), findsNothing);

    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);
    expect(find.text('Old snack'), findsOneWidget);

    // Budget shows the same period, and counts it there.
    await goTo(tester, 'Budget');
    expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);
    expect(tileText('Wants', '₱123.00'), findsOneWidget);
    await h.close(tester);
  });

  group('accounts', () {
    /// The picked chip among the accounts, or null without an account field.
    String? pickedAccount(WidgetTester tester) {
      final picked = [
        for (final c in tester.widgetList<AppChoiceChip>(
          find.byType(AppChoiceChip),
        ))
          if (c.selected && ['Cash', 'GCash', 'None'].contains(c.label))
            c.label,
      ];
      return picked.isEmpty ? null : picked.single;
    }

    Future<List<String?>> savedAccounts(WidgetTester tester) => h.run(
      tester,
      () async => [
        for (final r in await h.db.select(h.db.transactionsTable).get())
          r.accountId,
      ],
    );

    testWidgets('with no account there is no account field', (tester) async {
      await launch(tester);
      await tester.tap(find.byTooltip('Add transaction'));
      await h.settle(tester);
      expect(find.text('Paid from'), findsNothing);
      await h.tapText(tester, 'Income');
      expect(find.text('Goes to'), findsNothing);
    });

    testWidgets('starts on the last account used, and "None" saves without '
        'one', (tester) async {
      await launch(tester);
      final cash = await h.addAccount(tester, 'Cash', 100000);
      await h.settle(tester);
      final gcash = await h.addAccount(tester, 'GCash', 100000);
      await h.settle(tester);
      await h.logExpense(tester, 'Wants', 100, accountId: gcash);

      await tester.tap(find.byTooltip('Add transaction'));
      await h.settle(tester);
      expect(find.text('Paid from'), findsOneWidget);
      expect(pickedAccount(tester), 'GCash');
      await h.type(tester, 'Amount', '50');
      await tapChip(tester, chip('Wants'));
      await h.settle(tester);
      await tapChip(tester, chip('Cash'));
      await h.settle(tester);
      await tester.tap(button('Save'));
      await h.settle(tester);
      expect(await savedAccounts(tester), unorderedEquals([gcash, cash]));

      // Income starts there too, under its own label.
      await tester.tap(find.byTooltip('Add transaction'));
      await h.settle(tester);
      await h.type(tester, 'Amount', '70');
      await h.tapText(tester, 'Income');
      expect(find.text('Goes to'), findsOneWidget);
      await tapChip(tester, chip('None'));
      await h.settle(tester);
      await tester.tap(button('Save'));
      await h.settle(tester);
      expect(await savedAccounts(tester), unorderedEquals([gcash, cash, null]));
    });

    testWidgets('a savings deposit has no account field and saves none', (
      tester,
    ) async {
      await launch(tester);
      await h.addAccount(tester, 'Cash', 100000);
      await h.settle(tester);
      await tester.tap(find.byTooltip('Add transaction'));
      await h.settle(tester);
      await h.type(tester, 'Amount', '50');
      expect(pickedAccount(tester), 'Cash');
      await tapChip(tester, chip('Savings'));
      await h.settle(tester);
      expect(find.text('Paid from'), findsNothing);

      // Another category brings the field back with its choice.
      await tapChip(tester, chip('Wants'));
      await h.settle(tester);
      expect(pickedAccount(tester), 'Cash');
      await tapChip(tester, chip('Savings'));
      await h.settle(tester);
      await tester.tap(button('Save'));
      await h.settle(tester);
      expect(await savedAccounts(tester), [null]);
    });

    testWidgets('editing keeps an archived account, or none', (tester) async {
      await launch(tester);
      final cash = await h.addAccount(tester, 'Cash', 100000);
      await h.settle(tester);
      await h.addAccount(tester, 'GCash', 0);
      await h.settle(tester);
      await h.logExpense(tester, 'Wants', 11100, accountId: cash);
      await h.logExpense(tester, 'Wants', 22200);
      await h.run(
        tester,
        () => h.data.read(accountActionsProvider).archive(cash),
      );
      await h.settle(tester);
      await goTo(tester, 'Activity');

      await h.tapText(tester, '-₱222.00');
      expect(pickedAccount(tester), 'None');
      expect(chip('Cash'), findsNothing);
      await tester.binding.handlePopRoute();
      await h.settle(tester);

      await h.tapText(tester, '-₱111.00');
      expect(pickedAccount(tester), 'Cash');
      await h.type(tester, 'Amount', '112');
      await tester.tap(button('Save'));
      await h.settle(tester);
      expect(await savedAccounts(tester), unorderedEquals([cash, null]));
    });
  });

  testWidgets('typing in the edit sheet is never overwritten', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await seed(
      tester,
      minor: 50000,
      on: DateTime.utc(2026, 11, 5),
      category: 'Wants',
    );
    await launch(tester, workdays: false);
    await goTo(tester, 'Activity');
    await tester.tap(find.byType(TransactionTile));
    await h.settle(tester);
    await h.type(tester, 'Amount', '12');

    // Another transaction is saved while the user is typing.
    await seed(
      tester,
      minor: 100,
      on: DateTime.utc(2026, 11, 6),
      category: 'Wants',
    );
    await h.settle(tester);
    expect(BudgetHarness.fieldText(tester, 'Amount'), '12');
    await h.close(tester);
  });
}
