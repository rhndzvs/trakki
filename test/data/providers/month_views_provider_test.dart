import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/month_views_provider.dart';
import 'package:trakki/data/providers/repository_providers.dart';
import 'package:trakki/domain/domain.dart';

import '../../helpers/test_database.dart';

/// Waits until [provider] produces a value that matches [test].
Future<T> waitFor<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
  bool Function(T value) test,
) {
  final done = Completer<T>();
  final sub = container.listen<AsyncValue<T>>(provider, (_, next) {
    if (next.hasValue && test(next.requireValue) && !done.isCompleted) {
      done.complete(next.requireValue);
    }
  }, fireImmediately: true);
  return done.future
      .timeout(const Duration(seconds: 5))
      .whenComplete(sub.close);
}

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
    'monthViewProvider finds one month and returns null for unknown ids',
    () async {
      await container
          .read(settingsRepositoryProvider)
          .save(BudgetSettings.defaults());
      final views = await waitFor(
        container,
        monthViewsProvider,
        (v) => v.isNotEmpty,
      );
      final id = views[2].record.id;

      final one = await waitFor(
        container,
        monthViewProvider(id),
        (v) => v != null,
      );
      expect(one!.record.key, '2027-01');
      final missing = await waitFor(
        container,
        monthViewProvider(-1),
        (_) => true,
      );
      expect(missing, isNull);
    },
  );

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
