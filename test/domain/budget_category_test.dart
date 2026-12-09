import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  test('category labels match DESIGN.md', () {
    expect(BudgetCategory.values.map((c) => c.label), [
      'Commute',
      'Savings',
      'Wants',
      'Family Support',
    ]);
  });
}
