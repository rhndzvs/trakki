import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers/clock_provider.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/plan_month_views_provider.dart';
import 'package:trakki/data/providers/repository_providers.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/wait_for.dart';

void main() {
  late ProviderContainer container;
  final today = DateTime(2026, 12, 11);

  setUp(() {
    final db = testDatabase();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWith((ref) => db),
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 12, 11, 9))),
      ],
    );
    // Stop listening before closing, or close() waits on open queries.
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  test('month views are empty before setup', () async {
    final views = await waitFor(container, planMonthViewsProvider, (_) => true);
    expect(views, isEmpty);
  });

  test('month views calculate the Intern example and update live', () async {
    await container
        .read(planSetupRepositoryProvider)
        .create(internDraft(), today: today);
    var views = await waitFor(
      container,
      planMonthViewsProvider,
      (v) => v.length == 7,
    );

    // Worked example 1: ₱500 × 20 weekdays from Nov 3, 2026.
    final nov = views.first;
    final r = nov.result;
    Category named(String n) =>
        r.categories.firstWhere((c) => c.category.name == n).category;
    expect(nov.span.start, DateTime.utc(2026, 11, 3));
    expect(r.income, 1000000);
    expect(r[named('Commute').id]!.budget, 176000);
    expect(r[named('Savings').id]!.budget, 412000);
    expect(r[named('Wants').id]!.budget, 164800);
    expect(r[named('Family Support').id]!.budget, 247200);

    // Editing inputs recalculates.
    final commute = named('Commute');
    await container
        .read(planMonthRepositoryProvider)
        .update(
          nov.month.withInput(commute.id, (i) => i.copyWith(days: () => 9)),
        );
    views = await waitFor(
      container,
      planMonthViewsProvider,
      (v) => v.first.result[commute.id]!.actual == 198000,
    );
    expect(views.first.result.issues.single.type, PlanIssueType.capExceeded);

    // Adding an entry updates actuals.
    final wants = named('Wants');
    await container
        .read(planEntryRepositoryProvider)
        .add(
          monthId: nov.month.id,
          categoryId: wants.id,
          date: DateTime.utc(2026, 11, 20),
          note: '',
          amount: 50000,
        );
    views = await waitFor(
      container,
      planMonthViewsProvider,
      (v) => v.first.result[wants.id]!.actual == 50000,
    );
    expect(views.first.entries, hasLength(1));
  });
}
