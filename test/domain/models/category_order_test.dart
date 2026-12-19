import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/calculators/budget_calculator.dart';
import 'package:trakki/domain/calculators/period_categories.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/category_order.dart';

import '../calculators/test_fixtures.dart';

void main() {
  /// Same sort order and same name: only the id tells them apart.
  Category twin(String id, {CategoryKind kind = CategoryKind.spending}) =>
      category(id, kind: kind).copyWith(name: 'Same');

  List<String> ids(Iterable<Category> list) => [for (final c in list) c.id];

  test('sortOrder first, then name, then id', () {
    final list = [
      category('b', sortOrder: 1),
      twin('z'),
      category('a', sortOrder: 1),
      twin('m'),
    ]..sort(compareCategories);
    expect(ids(list), ['m', 'z', 'a', 'b']);
  });

  test('full ties come out in the same order from any input order', () {
    final twins = [twin('c'), twin('a'), twin('d'), twin('b')];
    for (var i = 0; i < twins.length; i++) {
      final input = [...twins.skip(i), ...twins.take(i)];
      expect(ids([...input]..sort(compareCategories)), ['a', 'b', 'c', 'd']);
      expect(
        ids(
          PeriodCategories.forPeriod(
            all: input.reversed.toList(),
            periodKey: '2026-11',
            allocations: const [],
            transactions: const [],
          ),
        ),
        ['a', 'b', 'c', 'd'],
      );
    }
  });

  test('the leftover bonus goes to the first savings category in that '
      'order, never to whichever was read first', () {
    final first = twin('a', kind: CategoryKind.savings);
    final second = twin('b', kind: CategoryKind.savings);
    expect(BudgetCalculator.bonusSavingsCategory([second, first]), first);
    expect(BudgetCalculator.bonusSavingsCategory([first, second]), first);
  });
}
