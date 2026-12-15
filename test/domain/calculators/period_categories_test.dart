import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/calculators/period_categories.dart';
import 'package:trakki/domain/models/category.dart';

import 'test_fixtures.dart';

void main() {
  final wants = category('wants', sortOrder: 2);
  final savings = category('savings', kind: CategoryKind.savings);
  final commute = category(
    'commute',
    kind: CategoryKind.rateQuantity,
    sortOrder: 1,
  );
  final oldPlanned = category('oldPlanned', sortOrder: 3, archived: true);
  final oldSpent = category('oldSpent', sortOrder: 4, archived: true);
  final oldUnused = category('oldUnused', sortOrder: 5, archived: true);
  final all = [oldUnused, oldSpent, oldPlanned, wants, commute, savings];

  final allocations = [
    fixed('oldPlanned', 5000),
    fixed('oldUnused', 5000, periodKey: '2026-10'), // another period
  ];
  final transactions = [expense('oldSpent', 100, day(2026, 11, 10))];

  List<String> ids(List<Category> list) => [for (final c in list) c.id];

  group('forPeriod (Budget)', () {
    test('active categories plus archived ones with history, in order', () {
      final shown = PeriodCategories.forPeriod(
        all: all,
        periodKey: '2026-11',
        allocations: allocations,
        transactions: transactions,
      );
      expect(ids(shown), [
        'savings',
        'commute',
        'wants',
        'oldPlanned',
        'oldSpent',
      ]);
    });

    test('an archived category with neither appears nowhere', () {
      final shown = PeriodCategories.forPeriod(
        all: all,
        periodKey: '2026-11',
        allocations: const [],
        transactions: const [],
      );
      expect(ids(shown), ['savings', 'commute', 'wants']);
    });

    test('an allocation in another period does not count', () {
      final shown = PeriodCategories.forPeriod(
        all: all,
        periodKey: '2026-10',
        allocations: allocations,
        transactions: const [],
      );
      expect(ids(shown), contains('oldUnused'));
      expect(ids(shown), isNot(contains('oldPlanned')));
    });
  });

  group('forActivityFilter', () {
    test('no rate × quantity; archived only with transactions', () {
      final shown = PeriodCategories.forActivityFilter(
        all: all,
        transactions: transactions,
      );
      expect(ids(shown), ['savings', 'wants', 'oldSpent']);
    });
  });
}
