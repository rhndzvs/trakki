import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/messages/validation_messages.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  test('over-allocation explains the total and the fix', () {
    expect(
      ValidationMessages.overAllocated(11000),
      'Allocations total 110%. Reduce one category so the total is 100% or less.',
    );
  });

  test('every input error has a message for money and percentages', () {
    for (final e in InputError.values) {
      expect(ValidationMessages.money(e), isNotEmpty);
      expect(ValidationMessages.percent(e), isNotEmpty);
    }
    expect(
      ValidationMessages.percent(InputError.outOfRange),
      'Use a value from 0 to 100.',
    );
  });
}
