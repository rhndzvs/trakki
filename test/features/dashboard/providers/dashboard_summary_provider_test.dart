import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/month_views_provider.dart';
import 'package:trakki/data/providers/repository_providers.dart';
import 'package:trakki/domain/domain.dart';
import 'package:trakki/features/dashboard/providers/dashboard_summary_provider.dart';

import '../../../helpers/test_database.dart';
import '../../../helpers/wait_for.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    final db = testDatabase();
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWith((ref) => db)],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  test('totals update live when entries are added', () async {
    await container
        .read(settingsRepositoryProvider)
        .save(
          BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000),
        );
    final views = await waitFor(
      container,
      monthViewsProvider,
      (v) => v.length == 7,
    );

    var s = await waitFor(
      container,
      dashboardSummaryProvider,
      (s) => s.months.length == 7,
    );
    expect(s.totalAllowance, 6500000); // 130 weekdays × ₱500
    expect(s.totalWants, 0);

    await container
        .read(entryRepositoryProvider)
        .add(
          views[1].record.id,
          Entry(
            category: BudgetCategory.wants,
            date: DateTime(2026, 12, 2),
            note: 'Movie',
            amount: 45000,
          ),
        );
    s = await waitFor(
      container,
      dashboardSummaryProvider,
      (s) => s.totalWants == 45000,
    );
    expect(s.months[1].wants, 45000);
  });
}
