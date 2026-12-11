import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/messages/validation_messages.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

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

  test('day messages name the allowed range', () {
    expect(
      ValidationMessages.days(InputError.outOfRange, 28),
      'Use a number from 0 to 28.',
    );
    expect(
      ValidationMessages.days(InputError.empty, 28),
      'Enter a number of days.',
    );
  });

  test('zero entry amount has its own message', () {
    expect(
      ValidationMessages.money(InputError.zero),
      'Enter an amount above ₱0.00.',
    );
  });
}
