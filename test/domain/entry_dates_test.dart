import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

void main() {
  group('entryDateRange', () {
    test(
      'covers the whole calendar month, even a partial internship month',
      () {
        final r = entryDateRange(2026, 11);
        expect(r.first, DateTime(2026, 11, 1));
        expect(r.last, DateTime(2026, 11, 30));
      },
    );

    test('handles February and the year end', () {
      expect(entryDateRange(2027, 2).last, DateTime(2027, 2, 28));
      expect(entryDateRange(2026, 12).last, DateTime(2026, 12, 31));
    });
  });

  group('defaultEntryDate', () {
    test('is today, without the time, when today is in the month', () {
      expect(
        defaultEntryDate(2026, 12, DateTime(2026, 12, 10, 17, 45)),
        DateTime(2026, 12, 10),
      );
    });

    test("is the month's first day when today is outside it", () {
      expect(
        defaultEntryDate(2027, 1, DateTime(2026, 12, 10)),
        DateTime(2027, 1, 1),
      );
      expect(
        defaultEntryDate(2026, 11, DateTime(2026, 12, 10)),
        DateTime(2026, 11, 1),
      );
    });
  });
}
