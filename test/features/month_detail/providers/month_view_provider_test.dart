import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/plan_month_views_provider.dart';
import 'package:trakki/data/providers/repository_providers.dart';
import 'package:trakki/features/month_detail/providers/month_view_provider.dart';

import '../../../helpers/plan_fixtures.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/wait_for.dart';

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

  test(
    'monthViewProvider finds one month and returns null for unknown ids',
    () async {
      await container
          .read(planSetupRepositoryProvider)
          .create(internDraft(dailyRate: null), today: DateTime(2026, 11, 15));
      final views = await waitFor(
        container,
        planMonthViewsProvider,
        (v) => v.isNotEmpty,
      );
      final id = views[2].month.id;

      final one = await waitFor(
        container,
        monthViewProvider(id),
        (v) => v != null,
      );
      expect(one!.ref.key, '2027-01');
      final missing = await waitFor(
        container,
        monthViewProvider('no-such-month'),
        (_) => true,
      );
      expect(missing, isNull);
    },
  );
}
