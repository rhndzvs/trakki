import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/validators/profile_validator.dart';

void main() {
  test('clean trims, and turns blank into no name', () {
    expect(ProfileValidator.clean('  Ana Maria '), 'Ana Maria');
    for (final empty in [null, '', '   ']) {
      expect(ProfileValidator.clean(empty), isNull);
    }
  });

  test('up to 15 characters, not counting spaces around the name', () {
    expect(ProfileValidator.isTooLong(''), isFalse);
    expect(ProfileValidator.isTooLong('x' * 15), isFalse);
    expect(ProfileValidator.isTooLong('  ${'x' * 15}  '), isFalse);
    expect(ProfileValidator.isTooLong('x' * 16), isTrue);
  });

  test('an older, longer saved name is fine until it changes', () {
    final saved = 'x' * 30;
    expect(ProfileValidator.isTooLong(saved, savedName: saved), isFalse);
    expect(ProfileValidator.isTooLong('x' * 29, savedName: saved), isTrue);
    expect(ProfileValidator.isTooLong('x' * 15, savedName: saved), isFalse);
  });
}
