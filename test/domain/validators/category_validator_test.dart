import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/validators/category_validator.dart';

void main() {
  CategoryValidationError? check({
    String name = 'Wants',
    CategoryKind kind = CategoryKind.spending,
    String iconKey = 'shoppingBag',
    String colorKey = 'lilac',
    Money? unitRate,
    String? unitLabel,
  }) => CategoryValidator.check(
    name: name,
    kind: kind,
    iconKey: iconKey,
    colorKey: colorKey,
    unitRate: unitRate,
    unitLabel: unitLabel,
  );

  CategoryValidationError? perUnit({Money? rate, String? label}) => check(
    name: 'Commute',
    kind: CategoryKind.rateQuantity,
    iconKey: 'bus',
    colorKey: 'sky',
    unitRate: rate,
    unitLabel: label,
  );

  test('a normal spending category is valid', () {
    expect(check(), isNull);
  });

  group('name', () {
    test('empty or only spaces is refused', () {
      expect(check(name: ''), CategoryValidationError.nameEmpty);
      expect(check(name: '   '), CategoryValidationError.nameEmpty);
    });

    test('30 characters is fine, 31 is too long', () {
      expect(check(name: 'a' * 30), isNull);
      expect(check(name: 'a' * 31), CategoryValidationError.nameTooLong);
    });

    test('spaces around the name do not count', () {
      expect(check(name: '  ${'a' * 30}  '), isNull);
    });
  });

  test('icon and color must come from the registries', () {
    expect(check(iconKey: 'rocket'), CategoryValidationError.unknownIcon);
    expect(check(colorKey: 'neon'), CategoryValidationError.unknownColor);
  });

  group('per-unit cost', () {
    test('needs a default rate and a unit label', () {
      expect(perUnit(label: 'onsite day'), CategoryValidationError.rateMissing);
      expect(
        perUnit(rate: const Money(22000)),
        CategoryValidationError.unitLabelEmpty,
      );
      expect(
        perUnit(rate: const Money(22000), label: '  '),
        CategoryValidationError.unitLabelEmpty,
      );
      expect(perUnit(rate: const Money(22000), label: 'onsite day'), isNull);
    });

    test('a rate of 0 is fine, a negative one is not', () {
      expect(perUnit(rate: Money.zero, label: 'day'), isNull);
      expect(
        perUnit(rate: const Money(-1), label: 'day'),
        CategoryValidationError.rateNegative,
      );
    });

    test('the unit label is at most 20 characters', () {
      expect(perUnit(rate: Money.zero, label: 'a' * 20), isNull);
      expect(
        perUnit(rate: Money.zero, label: 'a' * 21),
        CategoryValidationError.unitLabelTooLong,
      );
    });

    test('other kinds ignore rate and label', () {
      expect(check(unitRate: const Money(-5)), isNull);
    });
  });
}
