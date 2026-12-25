import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/validators/income_validator.dart';

void main() {
  IncomeValidationError? check({
    String name = 'Allowance',
    Money? amount = const Money(500000),
    String start = '2026-11',
  }) => IncomeValidator.check(
    name: name,
    amount: amount,
    startsInPeriod: start,
    currentKey: '2026-11',
  );

  test('a normal source is valid', () {
    expect(check(), isNull);
  });

  test('name: empty, spaces, and over 30 characters are refused', () {
    expect(check(name: ''), IncomeValidationError.nameEmpty);
    expect(check(name: '   '), IncomeValidationError.nameEmpty);
    expect(check(name: 'a' * 30), isNull);
    expect(check(name: '  ${'a' * 30}  '), isNull);
    expect(check(name: 'a' * 31), IncomeValidationError.nameTooLong);
  });

  group('shortenName', () {
    test('a name that fits is unchanged', () {
      for (final name in ['Salary', 'a' * 30, '  ${'a' * 30}  ']) {
        expect(IncomeValidator.shortenName(name), name);
      }
    });

    test('a longer one keeps its first 30 characters', () {
      expect(IncomeValidator.shortenName('${'a' * 30}b'), 'a' * 30);
      expect(IncomeValidator.shortenName('  ${'a' * 40}'), 'a' * 30);
    });

    test('no space is left at the cut', () {
      expect(IncomeValidator.shortenName('${'a' * 29} bcd'), 'a' * 29);
    });

    test('an emoji at the cut is kept whole or left out', () {
      // An emoji counts as two.
      expect(IncomeValidator.shortenName('${'a' * 28}💰b'), '${'a' * 28}💰');
      expect(IncomeValidator.shortenName('${'a' * 29}💰b'), 'a' * 29);
    });
  });

  test('amount must be more than zero', () {
    expect(check(amount: null), IncomeValidationError.amountNotPositive);
    expect(check(amount: Money.zero), IncomeValidationError.amountNotPositive);
    expect(
      check(amount: const Money(-1)),
      IncomeValidationError.amountNotPositive,
    );
    expect(check(amount: const Money(1)), isNull);
  });

  test('start: today back to 24 periods, never later or further', () {
    expect(check(start: '2026-12'), IncomeValidationError.startInFuture);
    expect(check(start: '2027-01'), IncomeValidationError.startInFuture);
    expect(check(start: '2024-11'), isNull); // exactly 24 back
    expect(check(start: '2024-10'), IncomeValidationError.startTooFarBack);
  });
}
