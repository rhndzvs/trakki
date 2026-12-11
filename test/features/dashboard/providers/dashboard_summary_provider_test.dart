import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/plan_month_views_provider.dart';
import 'package:trakki/data/providers/repository_providers.dart';
import 'package:trakki/data/providers/today_provider.dart';
import 'package:trakki/domain/plan/plan_domain.dart';
import 'package:trakki/features/dashboard/providers/dashboard_summary_provider.dart';

import '../../../helpers/plan_fixtures.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/wait_for.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    final db = testDatabase();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWith((ref) => db),
        todayProvider.overrideWithValue(DateTime(2026, 11, 15)),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  test('totals cover the whole plan and update live', () async {
    await container
        .read(planSetupRepositoryProvider)
        .create(internDraft(), today: DateTime(2026, 11, 15));
    final views = await waitFor(
      container,
      planMonthViewsProvider,
      (v) => v.length == 7,
    );

    var s = await waitFor(
      container,
      dashboardSummaryProvider,
      (s) => s != null && s.months.length == 7,
    );
    expect(s!.range.isWholePlan, isTrue);
    expect(s.totalIncome, 6500000); // 130 weekdays × ₱500
    final wants = views.first.result.categories
        .firstWhere((c) => c.category.name == 'Wants')
        .category;
    expect(s.categories.firstWhere((c) => c.category.id == wants.id).actual, 0);

    await container
        .read(planEntryRepositoryProvider)
        .add(
          monthId: views[1].month.id,
          categoryId: wants.id,
          date: DateTime.utc(2026, 12, 2),
          note: 'Movie',
          amount: 45000,
        );
    s = await waitFor<PlanSummary?>(
      container,
      dashboardSummaryProvider,
      (s) => s!.months[1].spentByCategory[wants.id] == 45000,
    );
    expect(
      s!.categories.firstWhere((c) => c.category.id == wants.id).actual,
      45000,
    );
  });
}
