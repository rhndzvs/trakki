import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  group('reconcileMonths keeps user data when dates change', () {
    final existing = generateMonths(
      DateTime(2026, 11, 3),
      DateTime(2027, 5, 3),
    ).map((m) => m.key);

    test('extending the period only creates the new months', () {
      final r = reconcileMonths(
        existingKeys: existing,
        start: DateTime(2026, 10, 15),
        end: DateTime(2027, 6, 30),
      );
      expect(r.toCreate.map((m) => m.key), ['2026-10', '2027-06']);
      expect(r.outsideRange, isEmpty);
    });

    test('shortening the period reports, but does not delete, old months', () {
      final r = reconcileMonths(
        existingKeys: existing,
        start: DateTime(2026, 12, 1),
        end: DateTime(2027, 3, 31),
      );
      expect(r.toCreate, isEmpty);
      expect(r.outsideRange, ['2026-11', '2027-04', '2027-05']);
    });

    test('no stored months creates them all', () {
      final r = reconcileMonths(
        existingKeys: const [],
        start: DateTime(2026, 11, 3),
        end: DateTime(2027, 5, 3),
      );
      expect(r.toCreate, hasLength(7));
    });
  });
}
