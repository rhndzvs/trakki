import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/repositories/category_repository.dart';
import 'package:trakki/domain/templates/starter_template.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/features/budget/presentation/screens/budget_screen.dart';
import 'package:trakki/shared/widgets/display/category_tile.dart';
import 'package:trakki/shared/widgets/inputs/app_text_field.dart';

import '../../data/test_harness.dart';

// Midday UTC, so the phone's local day is Nov 20, 2026 in any common time
// zone. With start day 3 that is the period Nov 3 - Dec 2, 2026 (2026-11).
final DateTime _now = DateTime.utc(2026, 11, 20, 12);
DateTime _clock() => _now;

/// Returns the categories in reverse sort order, to prove the screen does
/// not rely on the order a repository returns.
class _ReversedCategories implements CategoryRepository {
  _ReversedCategories(this._inner);

  final CategoryRepository _inner;

  @override
  Stream<List<Category>> watchActive() =>
      _inner.watchActive().map((list) => list.reversed.toList());

  @override
  Stream<List<Category>> watchAll() =>
      _inner.watchAll().map((list) => list.reversed.toList());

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
  Future<void> reorder(List<String> idsInOrder) => _inner.reorder(idsInOrder);

  @override
  Future<void> archive(String id) => _inner.archive(id);

  @override
  Future<void> unarchive(String id) => _inner.unarchive(id);

  @override
  Future<void> delete(String id) => _inner.delete(id);
}

void main() {
  late AppDatabase db;
  late ProviderContainer data;

  setUp(() {
    db = openTestDatabase();
    // Real repositories on the same database, for setting up and checking
    // data outside the widget tree.
    data = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(_clock),
      ],
    );
  });

  tearDown(() async {
    data.dispose();
    await db.close();
  });

  /// Runs real database work. While the screen is open, do at most ONE
  /// write per call and [settle] in between: a write wakes the
  /// screen's streams, whose re-query runs on the test's fake clock and
  /// holds the database lock until the next pump. A second write in the
  /// same call would wait for that lock forever.
  Future<T> run<T>(WidgetTester tester, Future<T> Function() work) async =>
      (await tester.runAsync(work)) as T;

  /// Lets database work and stream updates finish. Not pumpAndSettle: the
  /// loading spinner animates forever.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Finishes onboarding with start day 3. [income] also creates this
  /// period's income row, as onboarding does.
  Future<void> onboard(
    WidgetTester tester, {
    StarterTemplate template = StarterTemplates.intern,
    IncomeDraft? income,
  }) => run(
    tester,
    () => data.read(finishOnboardingProvider)(
      OnboardingChoices(
        currencyCode: 'PHP',
        periodStartDay: 3,
        template: template,
        income: income,
      ),
    ),
  );

  const internship = IncomeDraft(
    name: 'Internship',
    payModel: PayModel.perDay,
    amount: Money(70000),
  );

  // Checks read the tables directly, never a repository stream: the screen
  // watches the same queries, Drift shares one stream per query, and that
  // stream belongs to the test's fake clock, so awaiting it from runAsync
  // would wait forever.

  Future<IncomeSourceRow> onlySource(WidgetTester tester) => run(
    tester,
    () async => (await db.select(db.incomeSourcesTable).get()).single,
  );

  Future<List<PeriodIncomeRow>> rows(WidgetTester tester, String key) => run(
    tester,
    () async => (await db.select(db.periodIncomeTable).get())
        .where((r) => r.periodKey == key && r.deletedAt == null)
        .toList(),
  );

  Future<String> categoryId(WidgetTester tester, String name) => run(
    tester,
    () async => (await db.select(db.categoriesTable).get())
        .singleWhere((c) => c.name == name)
        .id,
  );

  Future<int?> rowAmount(WidgetTester tester, String key) async {
    final found = await rows(tester, key);
    return found.isEmpty ? null : found.single.amountMinor;
  }

  /// A phone-sized screen; [tall] fits the whole list without scrolling.
  void useScreen(WidgetTester tester, {bool tall = false}) {
    tester.view.physicalSize = Size(1080, tall ? 9000 : 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> openBudget(
    WidgetTester tester, {
    List<Override> extra = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(_clock),
          ...extra,
        ],
        child: MaterialApp(theme: AppTheme.light, home: const BudgetScreen()),
      ),
    );
    await settle(tester);
  }

  /// Unmounts the screen inside the test, so no stream is left open when
  /// the database closes.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  Finder field(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byType(AppTextField),
    ),
    matching: find.byType(TextField),
  );

  TextEditingValue fieldValue(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.value;

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
    await settle(tester);
  }

  Finder tileText(String category, String text) => find.descendant(
    of: find.ancestor(
      of: find.text(category),
      matching: find.byType(CategoryTile),
    ),
    matching: find.text(text),
  );

  IconButton arrow(WidgetTester tester, String tooltip) =>
      tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );

  testWidgets('opens on the current period and creates its income row', (
    tester,
  ) async {
    useScreen(tester);
    await onboard(tester);
    // Added straight to the repository after onboarding, so no period has
    // a row for it yet. It started in January, so October may get one.
    final source = await run(
      tester,
      () => data
          .read(incomeSourceRepositoryProvider)
          .add(
            name: 'Internship',
            payModel: PayModel.perDay,
            amount: const Money(70000),
            startsInPeriod: '2026-01',
          ),
    );
    expect(await rowAmount(tester, '2026-11'), isNull);

    await openBudget(tester);

    expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
    expect(find.text('Back to this period'), findsNothing);
    expect(await rowAmount(tester, '2026-11'), 70000);
    expect(fieldValue(tester, 'Daily rate').text, '700.00');

    // November gets its own rate and workdays.
    final repo = data.read(periodIncomeRepositoryProvider);
    await run(
      tester,
      () => repo.setAmount('2026-11', source.id, const Money(80000)),
    );
    await settle(tester);
    await run(tester, () => repo.setUnits('2026-11', source.id, 20));
    await settle(tester);
    expect(find.text('₱16,000.00'), findsWidgets);

    // October has no earlier period, so it starts from the source's rate.
    await tester.tap(find.byTooltip('Previous period'));
    await settle(tester);
    expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);
    expect(find.text('Back to this period'), findsOneWidget);
    expect(await rowAmount(tester, '2026-10'), 70000);
    expect(fieldValue(tester, 'Daily rate').text, '700.00');
    expect(fieldValue(tester, 'Workdays').text, '');
    expect(find.text('₱16,000.00'), findsNothing);

    await tester.tap(find.text('Back to this period'));
    await settle(tester);
    expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Commute with no onsite days is on track, not over (6a report)', (
    tester,
  ) async {
    useScreen(tester, tall: true);
    await onboard(tester, income: internship);
    await openBudget(tester);

    // No workdays and no onsite days: income ₱0.00, Commute actual ₱0.00
    // against a fixed ₱1,760.00 allocation.
    expect(tileText('Commute', 'On track'), findsOneWidget);
    expect(find.textContaining('Over by'), findsNothing);
    // Allocated and Left are both ₱1,760.00; Actual is ₱0.00.
    expect(tileText('Commute', '₱1,760.00'), findsNWidgets(2));
    expect(tileText('Commute', '₱0.00'), findsOneWidget);
    // The ₱1,760.00 "over" is the plan against ₱0.00 income, in the banner.
    expect(
      find.text(
        'Your budget is ₱1,760.00 over your income. Lower an allocation to '
        'fix it.',
      ),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('Intern reference case: ₱700 × 20 workdays, 8 onsite days', (
    tester,
  ) async {
    useScreen(tester, tall: true);
    await onboard(tester, income: internship);
    final commute = await categoryId(tester, 'Commute');
    await run(
      tester,
      () => data
          .read(allocationRepositoryProvider)
          .setUnits('2026-11', commute, 8),
    );
    await openBudget(tester);
    expect(find.text('₱0.00'), findsWidgets);

    await type(tester, 'Workdays', '20');

    // Total income and this source's income.
    expect(find.text('₱14,000.00'), findsNWidgets(2));
    expect(find.text('₱1,040.00'), findsOneWidget); // unallocated
    expect(find.text('₱12,960.00'), findsOneWidget); // total allocated
    expect(tileText('Commute', 'Used all of it'), findsOneWidget);
    // Target and To go are both ₱5,240.00, because nothing is saved yet.
    expect(tileText('Savings', '₱5,240.00'), findsNWidgets(2));
    expect(tileText('Savings', '₱5,240.00 to go'), findsOneWidget);
    // Allocated and Left, because nothing is spent yet.
    expect(tileText('Wants', '₱2,800.00'), findsNWidgets(2));
    expect(find.textContaining('over your income'), findsNothing);
    await close(tester);
  });

  testWidgets('editing workdays updates income, unallocated, and summary', (
    tester,
  ) async {
    useScreen(tester, tall: true);
    await onboard(tester, income: internship);
    await openBudget(tester);

    await type(tester, 'Workdays', '10');
    expect(find.text('₱7,000.00'), findsNWidgets(2));

    await tester.tap(find.byTooltip('More workdays'));
    await settle(tester);
    expect(fieldValue(tester, 'Workdays').text, '11');
    expect(find.text('₱7,700.00'), findsNWidgets(2));
    final source = await onlySource(tester);
    final november = (await rows(tester, '2026-11')).single;
    expect(november.incomeSourceId, source.id);
    expect(november.units, 11);
    await close(tester);
  });

  testWidgets('editing the daily rate changes only the viewed period', (
    tester,
  ) async {
    useScreen(tester);
    await onboard(tester);
    // Started in October, so October and November both have a row.
    await run(
      tester,
      () => data
          .read(incomeActionsProvider)
          .add(
            const IncomeSourceDraft(
              name: 'Internship',
              payModel: PayModel.perDay,
              amount: Money(70000),
              startsInPeriod: '2026-10',
            ),
          ),
    );
    await openBudget(tester);

    await type(tester, 'Daily rate', '750');

    expect(await rowAmount(tester, '2026-11'), 75000);
    expect(await rowAmount(tester, '2026-10'), 70000);
    expect((await onlySource(tester)).amountMinor, 70000);
    expect(
      find.text(
        'Changes this period only. Later periods start from this rate.',
      ),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('invalid input shows an error and is not saved', (tester) async {
    useScreen(tester);
    await onboard(tester, income: internship);
    await openBudget(tester);

    await type(tester, 'Daily rate', '');
    expect(
      find.text('Enter an amount, or 0 if there is none.'),
      findsOneWidget,
    );
    await type(tester, 'Workdays', '40');
    expect(find.text('Enter a number from 0 to 31.'), findsOneWidget);

    expect(await rowAmount(tester, '2026-11'), 70000);
    await close(tester);
  });

  testWidgets('typing is never overwritten by a stream update', (tester) async {
    useScreen(tester);
    await onboard(tester, income: internship);
    await openBudget(tester);
    final source = await onlySource(tester);

    await type(tester, 'Daily rate', '75');
    final controller = tester
        .widget<TextField>(field('Daily rate'))
        .controller!;
    controller.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();

    // Saved elsewhere while the field still has focus.
    await run(
      tester,
      () => data
          .read(periodIncomeRepositoryProvider)
          .setAmount('2026-11', source.id, const Money(99900)),
    );
    await settle(tester);

    expect(await rowAmount(tester, '2026-11'), 99900);
    expect(fieldValue(tester, 'Daily rate').text, '75');
    expect(
      fieldValue(tester, 'Daily rate').selection,
      const TextSelection.collapsed(offset: 1),
    );
    await close(tester);
  });

  testWidgets('an over-allocated plan shows the exact excess', (tester) async {
    useScreen(tester);
    await onboard(
      tester,
      template: StarterTemplates.fiftyThirtyTwenty,
      income: const IncomeDraft(
        name: 'Allowance',
        payModel: PayModel.fixed,
        amount: Money(100000),
      ),
    );
    // Needs becomes a fixed ₱700.01 instead of 50%: with Wants 30% and
    // Savings 20% that is ₱1,200.01 planned from ₱1,000.00 of income.
    final needs = await categoryId(tester, 'Needs');
    await run(
      tester,
      () => data
          .read(allocationRepositoryProvider)
          .set(
            periodKey: '2026-11',
            categoryId: needs,
            mode: AllocationMode.fixed,
            value: 70001,
          ),
    );

    await openBudget(tester);

    expect(
      find.text(
        'Your budget is ₱200.01 over your income. Lower an allocation to '
        'fix it.',
      ),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('categories follow sortOrder whatever the repository order', (
    tester,
  ) async {
    useScreen(tester, tall: true);
    await onboard(tester, income: internship);

    await openBudget(
      tester,
      extra: [
        categoryRepositoryProvider.overrideWith(
          (ref) => _ReversedCategories(data.read(categoryRepositoryProvider)),
        ),
      ],
    );

    final names = tester
        .widgetList<CategoryTile>(find.byType(CategoryTile))
        .map((t) => t.line.category.name)
        .toList();
    expect(names, ['Commute', 'Savings', 'Wants', 'Family Support']);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Commute'), lessThan(top('Savings')));
    expect(top('Wants'), lessThan(top('Family Support')));
    await close(tester);
  });

  testWidgets('Wants status from real transactions', (tester) async {
    useScreen(tester, tall: true);
    await onboard(tester, income: internship);
    await openBudget(tester);
    await type(tester, 'Workdays', '20');
    final wants = await categoryId(tester, 'Wants');

    Future<void> spend(int minor) async {
      await run(
        tester,
        () => data
            .read(transactionRepositoryProvider)
            .add(
              type: TransactionType.expense,
              amount: Money(minor),
              occurredOn: DateTime.utc(2026, 11, 10),
              categoryId: wants,
            ),
      );
      await settle(tester);
    }

    await spend(252000);
    expect(tileText('Wants', '90% used'), findsOneWidget);

    await spend(28000);
    expect(tileText('Wants', 'Used all of it'), findsOneWidget);

    await spend(1);
    expect(tileText('Wants', 'Over by ₱0.01'), findsOneWidget);
    await close(tester);
  });

  testWidgets('arrows stop 24 periods back and at the current period', (
    tester,
  ) async {
    useScreen(tester);
    await onboard(tester);
    await openBudget(tester);

    // Today's period is the latest: the next arrow starts disabled.
    expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
    expect(arrow(tester, 'Next period').onPressed, isNull);

    for (var i = 0; i < 24; i++) {
      expect(arrow(tester, 'Previous period').onPressed, isNotNull);
      await tester.tap(find.byTooltip('Previous period'));
      await tester.pump();
    }
    await settle(tester);
    expect(arrow(tester, 'Previous period').onPressed, isNull);
    expect(find.text('Nov 3 - Dec 2, 2024'), findsOneWidget);

    expect(arrow(tester, 'Next period').onPressed, isNotNull);

    // One back from today, next works once and then stops on today.
    await tester.tap(find.text('Back to this period'));
    await tester.pump();
    await tester.tap(find.byTooltip('Previous period'));
    await settle(tester);
    expect(arrow(tester, 'Next period').onPressed, isNotNull);
    await tester.tap(find.byTooltip('Next period'));
    await settle(tester);
    expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
    expect(arrow(tester, 'Next period').onPressed, isNull);
    expect(find.text('Back to this period'), findsNothing);

    // No future period was ever set up.
    final futureIncome = await run(
      tester,
      () async => (await db.select(db.periodIncomeTable).get()).where(
        (r) => r.periodKey.compareTo('2026-11') > 0,
      ),
    );
    expect(futureIncome, isEmpty);
    await close(tester);
  });

  testWidgets('no income sources and no categories show empty states', (
    tester,
  ) async {
    useScreen(tester, tall: true);
    await onboard(tester, template: StarterTemplates.blank);
    await openBudget(tester);

    expect(
      find.text('No income yet. Add an income source in Settings.'),
      findsOneWidget,
    );
    expect(
      find.text('No categories yet. Add some in Settings.'),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('one-off income shows as its own calculated line', (
    tester,
  ) async {
    useScreen(tester, tall: true);
    await onboard(tester);
    await run(
      tester,
      () => data
          .read(transactionRepositoryProvider)
          .add(
            type: TransactionType.income,
            amount: const Money(50000),
            occurredOn: DateTime.utc(2026, 11, 5),
          ),
    );
    await openBudget(tester);

    expect(find.text('One-off income'), findsOneWidget);
    expect(find.text('₱500.00'), findsWidgets);
    await close(tester);
  });
}
