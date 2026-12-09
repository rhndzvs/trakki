import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  test('Entry cannot be commute', () {
    expect(
      () => Entry(
        category: BudgetCategory.commute,
        date: DateTime(2026),
        note: '',
        amount: 1,
      ),
      throwsA(isA<AssertionError>()),
    );
  });
}
