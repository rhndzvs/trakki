import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/constants/app_info.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/app_settings.dart';
import 'package:trakki/domain/models/app_theme_mode.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/repositories/category_repository.dart';
import 'package:trakki/domain/repositories/settings_repository.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/settings/presentation/screens/settings_screen.dart';
import 'package:trakki/features/settings/presentation/widgets/data_section.dart';
import 'package:trakki/features/settings/presentation/widgets/start_day_sheet.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/cards/app_card.dart';
import 'package:trakki/shared/widgets/display/app_icon.dart';
import 'package:trakki/shared/widgets/display/app_list_tile.dart';
import 'package:trakki/shared/widgets/display/category_tile.dart';
import 'package:trakki/shared/widgets/display/section_header.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';
import 'package:trakki/shared/widgets/inputs/app_segmented_control.dart';

import '../../support/app_test_cleanup.dart';
import '../../support/open_settings.dart';
import '../budget/budget_test_harness.dart';

/// Every category write goes to the real repository except [reorder],
/// which fails: the screen must then change nothing.
class _FailingReorder implements CategoryRepository {
  _FailingReorder(this._inner);

  final CategoryRepository _inner;

  @override
  Stream<List<Category>> watchActive() => _inner.watchActive();

  @override
  Stream<List<Category>> watchAll() => _inner.watchAll();

  @override
  Future<Category?> getById(String id) => _inner.getById(id);

  @override
  Future<Category> add({
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorKey,
    Money? unitRate,
    String? unitLabel,
  }) => _inner.add(
    name: name,
    kind: kind,
    iconKey: iconKey,
    colorKey: colorKey,
    unitRate: unitRate,
    unitLabel: unitLabel,
  );

  @override
  Future<void> rename(String id, String name) => _inner.rename(id, name);

  @override
  Future<void> recolor(String id, String colorKey) =>
      _inner.recolor(id, colorKey);

  @override
  Future<void> changeIcon(String id, String iconKey) =>
      _inner.changeIcon(id, iconKey);

  @override
  Future<void> setDefaults(String id, {Money? unitRate, String? unitLabel}) =>
      _inner.setDefaults(id, unitRate: unitRate, unitLabel: unitLabel);

  @override
  Future<void> reorder(List<String> idsInOrder) =>
      Future.error(StateError('disk full'));

  @override
  Future<void> archive(String id) => _inner.archive(id);

  @override
  Future<void> unarchive(String id) => _inner.unarchive(id);

  @override
  Future<void> delete(String id) => _inner.delete(id);
}

/// Reads the real settings, but saving always fails.
class _FailingCurrency implements SettingsRepository {
  _FailingCurrency(this._inner);

  final SettingsRepository _inner;

  @override
  Stream<AppSettings> watch() => _inner.watch();

  @override
  Future<AppSettings> get() => _inner.get();

  @override
  Future<AppSettings> update({
    String? currencyCode,
    int? periodStartDay,
    bool? onboardingDone,
    AppThemeMode? themeMode,
  }) => Future.error(StateError('disk full'));

  @override
  Future<AppSettings> setProfileName(String? name) =>
      _inner.setProfileName(name);
}

void main() {
  late BudgetHarness h;

  setUp(() => h = BudgetHarness());

  // Today is Nov 20, 2026; with start day 3 the period is Nov 3 - Dec 2.

  Future<void> launch(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
          ...overrides,
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  /// Intern template with ₱700 × 20 workdays (₱14,000.00) in 2026-11.
  Future<void> internWith20Days(WidgetTester tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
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

  /// A tab, or Settings, which is behind Home's profile circle.
  Future<void> goTo(WidgetTester tester, String tab) async {
    if (tab == 'Settings') return openSettings(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  Future<void> openCategories(WidgetTester tester) async {
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Categories');
  }

  Finder button(String label) => find.widgetWithText(AppButton, label).last;

  bool enabled(WidgetTester tester, String label) =>
      tester.widget<AppButton>(button(label)).onPressed != null;

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label));
    await tester.tap(button(label));
    await h.settle(tester);
  }

  Future<void> tapLabel(WidgetTester tester, String semanticsLabel) async {
    final target = find.bySemanticsLabel(semanticsLabel).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await h.settle(tester);
  }

  Finder tileText(String category, String text) =>
      BudgetHarness.tileText(category, text);

  /// Category names on Budget, top to bottom.
  List<String> budgetOrder(WidgetTester tester) {
    final tiles = tester.widgetList<CategoryTile>(find.byType(CategoryTile));
    return [for (final t in tiles) t.line.category.name];
  }

  Future<void> seedExpense(
    WidgetTester tester,
    String category,
    int minor,
  ) async {
    final id = await h.categoryId(tester, category);
    await h.run(
      tester,
      () => h.data
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              type: TransactionType.expense,
              amount: Money(minor),
              occurredOn: DateTime.utc(2026, 11, 10),
              categoryId: id,
            ),
          ),
    );
  }

  testWidgets('Settings lists categories and preferences, no Add button', (
    tester,
  ) async {
    await internWith20Days(tester);
    await launch(tester);
    await goTo(tester, 'Settings');

    expect(find.text('4 active'), findsOneWidget);
    expect(find.text('PHP · ₱'), findsOneWidget);
    expect(find.text('Day 3'), findsOneWidget);
    expect(find.byTooltip('Add transaction'), findsNothing);

    await h.tapText(tester, 'Categories');
    // A sub-screen inside the shell: tab bar stays, still no Add button.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byTooltip('Add transaction'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await h.settle(tester);
    expect(find.text('4 active'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('About is the last group, with only the version', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await launch(tester);
    await goTo(tester, 'Settings');

    final version = find.text(AppInfo.versionLabel);
    await tester.scrollUntilVisible(
      version,
      100,
      scrollable: find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final headers = tester.widgetList<SectionHeader>(
      find.byType(SectionHeader),
    );
    expect(headers.last.title, 'About');
    expect(
      tester.getTopLeft(find.text('About')).dy,
      greaterThan(tester.getBottomLeft(find.byType(DataSection)).dy),
    );

    final row = find.ancestor(of: version, matching: find.byType(AppListTile));
    expect(tester.widget<AppListTile>(row).onTap, isNull);
    final card = find.ancestor(of: version, matching: find.byType(AppCard));
    expect(
      find.descendant(of: card, matching: find.byType(Text)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.byType(AppIcon)),
      findsNothing,
    );
    await h.close(tester);
  });

  testWidgets('an appearance that cannot be saved changes nothing', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await launch(
      tester,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          _FailingCurrency(h.data.read(settingsRepositoryProvider)),
        ),
      ],
    );
    await goTo(tester, 'Settings');

    await h.tapText(tester, 'Dark');

    expect(
      find.text("We couldn't save that. Please try again."),
      findsOneWidget,
    );
    final control = tester.widget<AppSegmentedControl<AppThemeMode>>(
      find.byType(AppSegmentedControl<AppThemeMode>),
    );
    expect(control.selected, AppThemeMode.system);
    expect(
      Theme.of(tester.element(find.text('Dark'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('blank start: add a category, plan it, and spend from it', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(
      tester,
      template: StarterTemplates.blank,
      income: const IncomeDraft(
        name: 'Allowance',
        payModel: PayModel.fixed,
        amount: Money(1000000),
      ),
    );
    await launch(tester);
    await openCategories(tester);
    expect(
      find.text('No categories yet. Add one to start planning.'),
      findsOneWidget,
    );

    await h.tapText(tester, 'Add category');
    expect(find.text('Add category'), findsWidgets);
    await h.type(tester, 'Name', 'Food');
    await tapButton(tester, 'Save');
    expect(find.text('Category added'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);

    await goTo(tester, 'Budget');
    expect(tileText('Food', 'Not set'), findsOneWidget);

    await h.tapText(tester, 'Food');
    await h.type(tester, 'Percent of income', '10');
    await tapButton(tester, 'Save');
    expect(tileText('Food', '₱1,000.00'), findsWidgets);

    // The transaction sheet offers it right away.
    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    await h.type(tester, 'Amount', '250');
    await tester.tap(find.widgetWithText(AppChoiceChip, 'Food').last);
    await h.settle(tester);
    await tapButton(tester, 'Save');
    expect(tileText('Food', '₱250.00'), findsOneWidget); // spent
    expect(tileText('Food', '₱750.00'), findsOneWidget); // left
    await h.close(tester);
  });

  testWidgets('a per-unit cost category brings its unit to the plan', (
    tester,
  ) async {
    await internWith20Days(tester);
    await launch(tester);
    await openCategories(tester);

    await h.tapText(tester, 'Add category');
    await h.tapText(tester, 'Per-unit cost');
    expect(find.text('Periods with a saved rate keep it.'), findsOneWidget);
    await h.type(tester, 'Name', 'Parking');
    expect(enabled(tester, 'Save'), isFalse); // no rate or unit yet
    await h.type(tester, 'Default cost per unit', '50');
    await h.type(tester, 'Unit name', 'visit');
    expect(enabled(tester, 'Save'), isTrue);
    await tapButton(tester, 'Save');

    await goTo(tester, 'Budget');
    expect(tileText('Parking', 'Not set'), findsOneWidget);
    await h.tapText(tester, 'Parking');
    expect(BudgetHarness.fieldText(tester, 'Cost per visit'), '50.00');
    expect(find.text('Visits'), findsOneWidget);

    // Close Parking's sheet (a tap on the scrim), or it covers the Add button.
    await tester.tapAt(const Offset(20, 20));
    await h.settle(tester);
    expect(find.byType(BottomSheet), findsNothing);

    // Per-unit categories are never offered for transactions.
    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.widgetWithText(AppChoiceChip, 'Wants'), findsOneWidget);
    expect(find.widgetWithText(AppChoiceChip, 'Parking'), findsNothing);
    await h.close(tester);
  });

  testWidgets('edit name, icon, and color; the kind is read-only', (
    tester,
  ) async {
    await internWith20Days(tester);
    await launch(tester);
    await openCategories(tester);

    await h.tapText(tester, 'Wants');
    expect(find.text('Edit category'), findsOneWidget);
    expect(find.text('Spending'), findsWidgets);
    expect(find.byType(AppSegmentedControl<CategoryKind>), findsNothing);
    await h.type(tester, 'Name', 'Fun money');
    await tapLabel(tester, 'Game controller');
    await tapLabel(tester, 'Teal');
    await tapButton(tester, 'Save');
    expect(find.text('Saved changes'), findsOneWidget);

    final row = await h.run(
      tester,
      () async => (await h.db.select(h.db.categoriesTable).get()).singleWhere(
        (c) => c.name == 'Fun money',
      ),
    );
    expect(row.iconKey, 'gameController');
    expect(row.colorKey, 'teal');
    expect(row.kind, 'spending');

    await goTo(tester, 'Budget');
    expect(find.text('Fun money'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('validation keeps Save disabled with errors under fields', (
    tester,
  ) async {
    await internWith20Days(tester);
    await launch(tester);
    await openCategories(tester);
    await h.tapText(tester, 'Add category');

    expect(enabled(tester, 'Save'), isFalse);
    await h.type(tester, 'Name', 'x');
    await h.type(tester, 'Name', '');
    expect(find.text('Enter a name.'), findsOneWidget);
    await h.type(tester, 'Name', 'a' * 31);
    expect(
      find.text('Keep the name to 30 characters or fewer.'),
      findsOneWidget,
    );
    expect(enabled(tester, 'Save'), isFalse);
    await h.type(tester, 'Name', 'Parking');
    expect(enabled(tester, 'Save'), isTrue);

    await h.tapText(tester, 'Per-unit cost');
    await h.type(tester, 'Default cost per unit', '50');
    await h.type(tester, 'Unit name', 'x');
    await h.type(tester, 'Unit name', '');
    expect(find.text('Enter a unit name.'), findsOneWidget);
    expect(enabled(tester, 'Save'), isFalse);
    // A minus sign can't be typed into a money field, so a negative
    // default never reaches the form (the rule is unit tested).
    await h.type(tester, 'Default cost per unit', '-5');
    expect(BudgetHarness.fieldText(tester, 'Default cost per unit'), '50.00');

    final rows = await h.run(
      tester,
      () => h.db.select(h.db.categoriesTable).get(),
    );
    expect(rows, hasLength(4));
    await h.close(tester);
  });

  testWidgets('reordering in Settings changes the order on Budget', (
    tester,
  ) async {
    await internWith20Days(tester);
    await launch(tester);
    await goTo(tester, 'Budget');
    expect(budgetOrder(tester), [
      'Commute',
      'Savings',
      'Wants',
      'Family Support',
    ]);

    await openCategories(tester);
    // Same as dropping Family Support at the top with the drag handle.
    tester
        .widget<SliverReorderableList>(find.byType(SliverReorderableList))
        .onReorderItem!(3, 0);
    await h.settle(tester);

    await goTo(tester, 'Budget');
    expect(budgetOrder(tester), [
      'Family Support',
      'Commute',
      'Savings',
      'Wants',
    ]);
    await h.close(tester);
  });

  testWidgets('a failed reorder changes nothing', (tester) async {
    await internWith20Days(tester);
    await launch(
      tester,
      overrides: [
        // The real repository on the same database, but reorder fails.
        categoryRepositoryProvider.overrideWithValue(
          _FailingReorder(h.data.read(categoryRepositoryProvider)),
        ),
      ],
    );
    await openCategories(tester);
    tester
        .widget<SliverReorderableList>(find.byType(SliverReorderableList))
        .onReorderItem!(3, 0);
    await h.settle(tester);
    expect(find.text("Couldn't save the new order."), findsOneWidget);

    final rows = await h.run(
      tester,
      () => h.db.select(h.db.categoriesTable).get(),
    );
    final order = {for (final r in rows) r.name: r.sortOrder};
    expect(order, {
      'Commute': 0,
      'Savings': 1,
      'Wants': 2,
      'Family Support': 3,
    });
    await goTo(tester, 'Budget');
    expect(budgetOrder(tester), [
      'Commute',
      'Savings',
      'Wants',
      'Family Support',
    ]);
    await h.close(tester);
  });

  testWidgets('archiving keeps history and hides it everywhere new', (
    tester,
  ) async {
    await internWith20Days(tester);
    await seedExpense(tester, 'Wants', 50000);
    await launch(tester);
    await goTo(tester, 'Budget');
    expect(tileText('Wants', '₱2,300.00'), findsOneWidget); // left

    await openCategories(tester);
    await h.tapText(tester, 'Wants');
    await tapButton(tester, 'Archive');
    expect(
      find.text(
        'Archive this category? Its history stays and you can restore it '
        'later.',
      ),
      findsOneWidget,
    );
    await tapButton(tester, 'Archive');
    expect(find.text('Archived'), findsWidgets);
    expect(find.text('1 archived'), findsOneWidget);
    // Gone from the active list (the Archived section starts collapsed).
    expect(find.text('Wants'), findsNothing);

    // This period keeps it, with the same numbers and an Archived label.
    await goTo(tester, 'Budget');
    expect(tileText('Wants', '₱2,300.00'), findsOneWidget);
    expect(tileText('Wants', 'Archived'), findsOneWidget);

    // It still has a transaction this period, so Activity can filter it.
    await goTo(tester, 'Activity');
    expect(find.widgetWithText(AppChoiceChip, 'Wants'), findsOneWidget);

    // Not offered for new transactions. Look only inside the sheet: Activity's
    // own Wants filter is still on the screen behind it.
    await tester.tap(find.byTooltip('Add transaction'));
    await h.settle(tester);
    expect(find.text('Add expense'), findsOneWidget);
    Finder sheetChip(String label) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.widgetWithText(AppChoiceChip, label),
    );
    expect(sheetChip('Savings'), findsOneWidget);
    expect(sheetChip('Wants'), findsNothing);
    await tester.tapAt(const Offset(20, 20));
    await h.settle(tester);
    expect(find.byType(BottomSheet), findsNothing);

    // Not copied into a new plan: October copies November's plan now.
    await goTo(tester, 'Budget');
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(find.textContaining('Plan copied'), findsOneWidget);
    expect(find.text('Wants'), findsNothing);
    final october = await h.allocations(tester, '2026-10');
    expect(october, hasLength(3));

    // Restore from the Archived section.
    await openCategories(tester);
    await tester.tap(find.widgetWithText(AppListTile, 'Archived'));
    await h.settle(tester);
    await tapButton(tester, 'Restore');
    expect(find.text('Wants restored'), findsOneWidget);
    final wants = await h.run(
      tester,
      () async => (await h.db.select(h.db.categoriesTable).get()).singleWhere(
        (c) => c.name == 'Wants',
      ),
    );
    expect(wants.archived, isFalse);
    expect(wants.sortOrder, 4); // the end of the active list
    await h.close(tester);
  });

  testWidgets('an archived category with only a plan stays off Activity', (
    tester,
  ) async {
    await internWith20Days(tester);
    final family = await h.categoryId(tester, 'Family Support');
    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(family),
    );
    await launch(tester);

    await goTo(tester, 'Budget');
    expect(tileText('Family Support', 'Archived'), findsOneWidget);

    await seedExpense(tester, 'Wants', 100);
    await h.settle(tester);
    await goTo(tester, 'Activity');
    expect(find.widgetWithText(AppChoiceChip, 'Wants'), findsOneWidget);
    expect(find.widgetWithText(AppChoiceChip, 'Family Support'), findsNothing);
    await h.close(tester);
  });

  testWidgets('USD changes the symbol on Budget and Activity', (tester) async {
    await internWith20Days(tester);
    await seedExpense(tester, 'Wants', 500);
    await launch(tester);
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Currency');
    expect(
      find.text(
        'Changing the currency only changes the symbol. Amounts are not '
        'converted.',
      ),
      findsOneWidget,
    );
    await h.tapText(tester, 'US Dollar');
    expect(find.text(r'USD · $'), findsOneWidget);

    await goTo(tester, 'Budget');
    expect(find.text(r'$14,000.00'), findsWidgets);
    expect(find.textContaining('₱'), findsNothing);

    await goTo(tester, 'Activity');
    expect(find.text(r'-$5.00'), findsOneWidget);
    expect(find.textContaining('₱'), findsNothing);
    await h.close(tester);
  });

  testWidgets('a currency that cannot be saved says so in view, over the '
      'long list', (tester) async {
    await h.onboard(tester);
    await launch(
      tester,
      overrides: [
        settingsRepositoryProvider.overrideWith(
          (ref) => _FailingCurrency(h.data.read(settingsRepositoryProvider)),
        ),
      ],
    );
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Currency');
    await h.tapText(tester, 'US Dollar');

    // Still open, with the banner on the screen and not below the list.
    expect(find.text('Philippine Peso'), findsOneWidget);
    expect(
      find.text("We couldn't save that. Please try again.").hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('a new start day warns, saves, and resets the period', (
    tester,
  ) async {
    await internWith20Days(tester);
    await launch(tester);
    await goTo(tester, 'Budget');
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);

    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Month starts on');
    expect(enabled(tester, 'Save'), isFalse); // nothing changed yet
    await h.type(tester, 'Day of the month', '5');
    expect(
      find.text(
        'Your months will start on day 5. Existing budgets stay, but '
        'transactions near the month edges may move to a different month. '
        'Workdays and onsite days you entered for this month stay with the '
        'old month, so this month starts empty.',
      ),
      findsOneWidget,
    );
    // The "Plan copied" snackbar from opening October sits over the sheet's
    // Save button until it times out.
    await tester.pump(const Duration(seconds: 5));
    await h.settle(tester);
    await tapButton(tester, 'Save');
    expect(find.text('Day 5'), findsOneWidget);

    // Back on today's period, counted from the 5th.
    await goTo(tester, 'Budget');
    expect(find.text('Nov 5 - Dec 4, 2026'), findsOneWidget);
    // Period keys are untouched: November's plan is still there.
    expect(await h.allocations(tester, '2026-11'), hasLength(4));
    await h.close(tester);
  });

  testWidgets('an invalid start day disables Save and writes nothing', (
    tester,
  ) async {
    await internWith20Days(tester);
    await launch(tester);
    await goTo(tester, 'Settings');
    await h.tapText(tester, 'Month starts on');

    await h.type(tester, 'Day of the month', '5');
    expect(enabled(tester, 'Save'), isTrue);

    await h.type(tester, 'Day of the month', '40');
    expect(find.text('Enter a number from 1 to 28.'), findsOneWidget);
    expect(enabled(tester, 'Save'), isFalse);
    // No warning about day 5 while the field shows 40.
    expect(find.text(StartDaySheet.warning(5)), findsNothing);

    await h.type(tester, 'Day of the month', '0');
    expect(enabled(tester, 'Save'), isFalse);
    await h.type(tester, 'Day of the month', '');
    expect(find.text('Enter a number.'), findsOneWidget);
    expect(enabled(tester, 'Save'), isFalse);

    // Close the sheet without saving: the start day is still 3.
    await tester.tapAt(const Offset(20, 20));
    await h.settle(tester);
    expect(find.byType(BottomSheet), findsNothing);
    final settings = await h.run(
      tester,
      () => h.db.select(h.db.appSettingsTable).getSingle(),
    );
    expect(settings.periodStartDay, 3);
    expect(find.text('Day 3'), findsOneWidget);
    await h.close(tester);
  });
}
