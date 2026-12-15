import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/validators/input_validators.dart';

void main() {
  group('name', () {
    test('rejects empty and whitespace-only names', () {
      expect(InputValidators.name(''), ValidationError.nameEmpty);
      expect(InputValidators.name('   '), ValidationError.nameEmpty);
      expect(InputValidators.name('\t\n'), ValidationError.nameEmpty);
    });

    test('accepts a real name', () {
      expect(InputValidators.name('Savings'), isNull);
      expect(InputValidators.name(' A '), isNull);
    });
  });

  group('nonNegativeAmount', () {
    test('zero and positive are fine', () {
      expect(InputValidators.nonNegativeAmount(Money.zero), isNull);
      expect(InputValidators.nonNegativeAmount(const Money(70000)), isNull);
    });

    test('negative is rejected', () {
      expect(
        InputValidators.nonNegativeAmount(const Money(-1)),
        ValidationError.amountNegative,
      );
    });
  });

  group('allocationValue', () {
    test('percent accepts 0 to 10000 basis points', () {
      expect(
        InputValidators.allocationValue(AllocationMode.percent, 0),
        isNull,
      );
      expect(
        InputValidators.allocationValue(AllocationMode.percent, 10000),
        isNull,
      );
    });

    test('percent rejects below 0 and above 10000', () {
      expect(
        InputValidators.allocationValue(AllocationMode.percent, -1),
        ValidationError.percentOutOfRange,
      );
      expect(
        InputValidators.allocationValue(AllocationMode.percent, 10001),
        ValidationError.percentOutOfRange,
      );
    });

    test('fixed accepts zero and large amounts but not negative', () {
      expect(InputValidators.allocationValue(AllocationMode.fixed, 0), isNull);
      expect(
        InputValidators.allocationValue(AllocationMode.fixed, 999999999),
        isNull,
      );
      expect(
        InputValidators.allocationValue(AllocationMode.fixed, -1),
        ValidationError.fixedNegative,
      );
    });
  });

  group('units', () {
    test('null and 0 to 31 are fine', () {
      expect(InputValidators.units(null), isNull);
      expect(InputValidators.units(0), isNull);
      expect(InputValidators.units(31), isNull);
    });

    test('below 0 and above 31 are rejected', () {
      expect(InputValidators.units(-1), ValidationError.unitsOutOfRange);
      expect(InputValidators.units(32), ValidationError.unitsOutOfRange);
    });
  });

  test('ensure throws only when there is an error', () {
    expect(() => InputValidators.ensure(null), returnsNormally);
    expect(
      () => InputValidators.ensure(ValidationError.nameEmpty),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.error,
          'error',
          ValidationError.nameEmpty,
        ),
      ),
    );
  });
}
