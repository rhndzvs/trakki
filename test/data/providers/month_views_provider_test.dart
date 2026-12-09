import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/month_views_provider.dart';
import 'package:trakki/data/providers/repository_providers.dart';
import 'package:trakki/domain/domain.dart';

import '../../helpers/test_database.dart';
import '../../helpers/wait_for.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    final db = testDatabase();
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWith((ref) => db)],
    );
    // Stop listening before closing, or close() waits on open queries.
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  test('month views are empty before setup', () async {
    final views = await waitFor(container, monthViewsProvider, (_) => true);
    expect(views, isEmpty);
  });

  test('month views calculate budgets and update live', () async {
    await container
        .read(settingsRepositoryProvider)
        .save(
          BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000),
        );
    var views = await waitFor(
      container,
      monthViewsProvider,
      (v) => v.length == 7,
    );

    final nov = views.first;
    expect(nov.span.start, DateTime.utc(2026, 11, 3));
    // ₱500 × 20 weekdays: the CLAUDE.md worked example.
    expect(nov.budget.monthlyAllowance, 1000000);
    expect(nov.budget[BudgetCategory.savings].budget, 412000);

    // Editing inputs recalculates.
    await container
        .read(monthRepositoryProvider)
        .updateInputs(nov.record.id, nov.record.inputs.copyWith(onsiteDays: 9));
    views = await waitFor(
      container,
      monthViewsProvider,
      (v) => v.first.budget[BudgetCategory.commute].actual == 198000,
    );
    expect(views.first.budget.issues.single.type, IssueType.commuteOverBudget);

    // Adding an entry updates actuals.
    await container
        .read(entryRepositoryProvider)
        .add(
          nov.record.id,
          Entry(
            category: BudgetCategory.wants,
            date: DateTime(2026, 11, 5),
            note: 'Snacks',
            amount: 30000,
          ),
        );
    views = await waitFor(
      container,
      monthViewsProvider,
      (v) => v.first.entries.isNotEmpty,
    );
    expect(views.first.budget[BudgetCategory.wants].actual, 30000);

    // Settings changes flow through too.
    await container
        .read(settingsRepositoryProvider)
        .save(
          BudgetSettings.defaults().copyWith(
            defaultDailyRate: () => 50000,
            commuteRatePerDay: 10000,
          ),
        );
    views = await waitFor(
      container,
      monthViewsProvider,
      (v) => v.first.budget[BudgetCategory.commute].actual == 90000,
    );
    expect(views.first.budget.issues, isEmpty);
  });

  test(
    'a month left outside the period uses its full calendar month',
    () async {
      final repo = container.read(settingsRepositoryProvider);
      await repo.save(BudgetSettings.defaults());
      await repo.save(
        BudgetSettings.defaults().copyWith(
          internshipStart: DateTime(2026, 12, 1),
        ),
      );
      final views = await waitFor(
        container,
        monthViewsProvider,
        (v) => v.first.span.start == DateTime.utc(2026, 11, 1),
      );
      expect(views.first.span.end, DateTime.utc(2026, 11, 30));
    },
  );
}
