import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/validators/category_validator.dart';

void main() {
  CategoryValidationError? check({
    String name = 'Wants',
    String iconKey = 'shoppingBag',
    String colorKey = 'lilac',
  }) =>
      CategoryValidator.check(name: name, iconKey: iconKey, colorKey: colorKey);

  test('a normal category is valid', () {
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
}
