import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/ids/uuid_generator.dart';

void main() {
  final generator = UuidV4Generator();

  test('ids are 36 characters of lowercase hex in 8-4-4-4-12 groups', () {
    for (var i = 0; i < 1000; i++) {
      final id = generator.newId();
      expect(id, hasLength(36));
      expect(uuidPattern.hasMatch(id), isTrue, reason: id);
      expect(id, id.toLowerCase());
    }
  });

  test('the version nibble is 4 and the variant is 8, 9, a or b', () {
    for (var i = 0; i < 1000; i++) {
      final id = generator.newId();
      expect(id[14], '4', reason: id);
      expect('89ab'.contains(id[19]), isTrue, reason: id);
    }
  });

  test('100,000 ids have no repeats', () {
    final ids = {for (var i = 0; i < 100000; i++) generator.newId()};
    expect(ids, hasLength(100000));
  });

  test('the pattern rejects anything that is not a lowercase UUID', () {
    for (final bad in [
      '',
      'id-1',
      '1B4E28BA-2FA1-41D2-883F-0016D3CCA427',
      '1b4e28ba2fa141d2883f0016d3cca427',
      '1b4e28ba-2fa1-41d2-883f-0016d3cca42',
    ]) {
      expect(uuidPattern.hasMatch(bad), isFalse, reason: bad);
    }
  });
}
