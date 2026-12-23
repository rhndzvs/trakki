import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/validators/profile_validator.dart';

void main() {
  test('clean trims, and turns blank into no name', () {
    expect(ProfileValidator.clean('  Ana Maria '), 'Ana Maria');
    for (final empty in [null, '', '   ']) {
      expect(ProfileValidator.clean(empty), isNull);
    }
  });

  test('up to 30 characters, not counting spaces around the name', () {
    expect(ProfileValidator.isTooLong('x' * 30), isFalse);
    expect(ProfileValidator.isTooLong('  ${'x' * 30}  '), isFalse);
    expect(ProfileValidator.isTooLong('x' * 31), isTrue);
  });
}
