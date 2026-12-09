import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  group('countWeekdays', () {
    test('counts Monday to Friday, both ends inclusive', () {
      // Mon Nov 2 to Sun Nov 8, 2026.
      expect(countWeekdays(DateTime(2026, 11, 2), DateTime(2026, 11, 8)), 5);
    });

    test('single weekday and single weekend day', () {
      expect(countWeekdays(DateTime(2027, 5, 3), DateTime(2027, 5, 3)), 1);
      expect(countWeekdays(DateTime(2027, 5, 1), DateTime(2027, 5, 1)), 0);
    });

    test('end before start gives 0', () {
      expect(countWeekdays(DateTime(2026, 11, 5), DateTime(2026, 11, 3)), 0);
    });

    test('ignores the time of day', () {
      expect(
        countWeekdays(
          DateTime(2026, 11, 2, 23, 59),
          DateTime(2026, 11, 3, 0, 1),
        ),
        2,
      );
    });
  });

  group(
    'generateMonths for the default period (Nov 3, 2026 – May 3, 2027)',
    () {
      final months = generateMonths(
        DateTime(2026, 11, 3),
        DateTime(2027, 5, 3),
      );

      test('gives 7 calendar months across the year boundary', () {
        expect(months.map((m) => m.key), [
          '2026-11',
          '2026-12',
          '2027-01',
          '2027-02',
          '2027-03',
          '2027-04',
          '2027-05',
        ]);
      });

      test('first and last months are partial', () {
        expect(months.first.start, DateTime.utc(2026, 11, 3));
        expect(months.first.end, DateTime.utc(2026, 11, 30));
        expect(months.last.start, DateTime.utc(2027, 5, 1));
        expect(months.last.end, DateTime.utc(2027, 5, 3));
      });

      test('full months cover the whole month, including February', () {
        expect(months[3].start, DateTime.utc(2027, 2, 1));
        expect(months[3].end, DateTime.utc(2027, 2, 28));
      });

      test('default internship days are the weekdays in each span', () {
        expect(months.map((m) => m.defaultInternshipDays), [
          20,
          23,
          21,
          20,
          23,
          22,
          1,
        ]);
      });
    },
  );

  group('generateMonths edge cases', () {
    test('start and end in the same month gives one span', () {
      final months = generateMonths(
        DateTime(2026, 11, 3),
        DateTime(2026, 11, 20),
      );
      expect(months, hasLength(1));
      expect(months.single.end, DateTime.utc(2026, 11, 20));
    });

    test('end before start gives no months', () {
      expect(
        generateMonths(DateTime(2027, 1, 1), DateTime(2026, 12, 1)),
        isEmpty,
      );
    });

    test('leap-year February ends on the 29th', () {
      final months = generateMonths(DateTime(2028, 2, 1), DateTime(2028, 3, 1));
      expect(months.first.end, DateTime.utc(2028, 2, 29));
    });
  });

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

  group('monthSpanFor', () {
    final start = DateTime(2026, 11, 3);
    final end = DateTime(2027, 5, 3);

    test('clips months inside the internship', () {
      final s = monthSpanFor(
        year: 2026,
        month: 11,
        internshipStart: start,
        internshipEnd: end,
      );
      expect(s.start, DateTime.utc(2026, 11, 3));
      expect(s.end, DateTime.utc(2026, 11, 30));
    });

    test('gives the full month when outside the internship', () {
      final s = monthSpanFor(
        year: 2027,
        month: 6,
        internshipStart: start,
        internshipEnd: end,
      );
      expect(s.start, DateTime.utc(2027, 6, 1));
      expect(s.end, DateTime.utc(2027, 6, 30));
    });
  });
}
