import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/templates/starter_template.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/budget/presentation/screens/budget_screen.dart';
import 'package:trakki/shared/widgets/display/category_tile.dart';
import 'package:trakki/shared/widgets/inputs/app_text_field.dart';

import '../../data/test_harness.dart';
import '../../support/app_test_cleanup.dart';
import '../../support/intern_template.dart';

// Midday UTC, so the phone's local day is Nov 20, 2026 in any common time
// zone. With start day 3 that is the period Nov 3 - Dec 2, 2026 (2026-11).
final DateTime budgetNow = DateTime.utc(2026, 11, 20, 12);
DateTime budgetClock() => budgetNow;

const IncomeDraft internship = IncomeDraft(
  name: 'Internship',
  payModel: PayModel.perDay,
  amount: Money(70000),
);

/// A Budget screen on an in-memory database with a fixed clock.
///
/// Database rules for widget tests (AGENTS.md, Testing):
/// - At most ONE write per [run], then [settle]. A write wakes the
///   screen's streams; their re-query runs on the test's fake clock and
///   holds the database lock until the next pump, so a second write in the
///   same `runAsync` would wait forever.
/// - Read with plain table selects, never a repository stream: the screen
///   shares those streams, and they only deliver when the test pumps.
/// - Create the harness in `setUp`: it registers closing the database right
///   away. Every `pumpWidget` registers unmounting the tree right after
///   ([unmountOnTearDown]), so a failing test still disposes the tree
///   first and never leaves the next test hanging.
class BudgetHarness {
  BudgetHarness() : db = openTestDatabase() {
    data = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(budgetClock),
      ],
    );
    closeDatabaseOnTearDown(db, before: data.dispose);
  }

  final AppDatabase db;

  /// Real repositories on the same database, for setup and checks.
  late final ProviderContainer data;

  Future<T> run<T>(WidgetTester tester, Future<T> Function() work) async =>
      (await tester.runAsync(work)) as T;

  /// Lets database work and stream updates finish.
  Future<void> settle(WidgetTester tester) => settleDatabase(tester);

  /// Finishes onboarding with start day 3; the template goes into 2026-11.
  /// A null [income] is "I'll add it later".
  Future<void> onboard(
    WidgetTester tester, {
    StarterTemplate template = internTemplate,
    IncomeDraft? income = internship,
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

  /// Adds [income] the way Settings does, starting in [startsInPeriod], so
  /// it has a row in every period from then through 2026-11.
  Future<void> addIncome(
    WidgetTester tester, {
    required String startsInPeriod,
    IncomeDraft income = internship,
  }) => run(
    tester,
    () => data
        .read(incomeActionsProvider)
        .add(
          IncomeSourceDraft(
            name: income.name,
            payModel: income.payModel,
            amount: income.amount,
            startsInPeriod: startsInPeriod,
          ),
        ),
  );

  Future<String> categoryId(WidgetTester tester, String name) => run(
    tester,
    () async => (await db.select(db.categoriesTable).get())
        .singleWhere((c) => c.name == name)
        .id,
  );

  /// Adds an account the way the Accounts screen does. Returns its id.
  Future<String> addAccount(WidgetTester tester, String name, int minor) => run(
    tester,
    () async =>
        (await data
                .read(accountActionsProvider)
                .add(
                  name: name,
                  iconKey: AccountIconKeys.wallet,
                  amount: Money(minor),
                ))
            .id,
  );

  /// Logs an expense, on Nov 10 unless [on] is given, and settles.
  Future<void> logExpense(
    WidgetTester tester,
    String categoryName,
    int minor, {
    String? accountId,
    DateTime? on,
  }) async {
    final id = await categoryId(tester, categoryName);
    await run(
      tester,
      () => data
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              type: TransactionType.expense,
              amount: Money(minor),
              occurredOn: on ?? DateTime.utc(2026, 11, 10),
              categoryId: id,
              accountId: accountId,
            ),
          ),
    );
    await settle(tester);
  }

  Future<List<AllocationRow>> allocations(WidgetTester tester, String key) =>
      run(
        tester,
        () async => (await db.select(db.allocationsTable).get())
            .where((r) => r.periodKey == key && r.deletedAt == null)
            .toList(),
      );

  Future<AllocationRow> allocation(
    WidgetTester tester,
    String key,
    String categoryName,
  ) async {
    final id = await categoryId(tester, categoryName);
    return (await allocations(
      tester,
      key,
    )).singleWhere((r) => r.categoryId == id);
  }

  /// A tall phone, so the whole Budget list is built without scrolling.
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 9000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(budgetClock),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const BudgetScreen()),
      ),
    );
    unmountOnTearDown(tester);
    await settle(tester);
  }

  /// Unmounts the screen in the middle of a test. Not needed at the end:
  /// [open] registers it.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  static Finder field(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byType(AppTextField),
    ),
    matching: find.byType(TextField),
  );

  static String fieldText(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  static Finder tileText(String category, String text) => find.descendant(
    of: find.ancestor(
      of: find.text(category),
      matching: find.byType(CategoryTile),
    ),
    matching: find.text(text),
  );
}
