import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/providers/database_provider.dart';
import 'package:trakki/data/providers/month_views_provider.dart';
import 'package:trakki/data/providers/repository_providers.dart';
import 'package:trakki/domain/domain.dart';
import 'package:trakki/features/month_detail/providers/month_view_provider.dart';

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
}
