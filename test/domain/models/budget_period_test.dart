import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/models/budget_period.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  group('start day 1 (calendar months)', () {
    test('key 2026-11 covers Nov 1 to Nov 30', () {
      final p = BudgetPeriod.fromKey('2026-11', 1);
      expect(p.start, d(2026, 11, 1));
      expect(p.end, d(2026, 11, 30));
    });

    test('containing picks the same month', () {
      expect(BudgetPeriod.containing(d(2026, 11, 1), 1).key, '2026-11');
      expect(BudgetPeriod.containing(d(2026, 11, 30), 1).key, '2026-11');
      expect(BudgetPeriod.containing(d(2026, 12, 1), 1).key, '2026-12');
    });

    test('31-day months end on the 31st', () {
      expect(BudgetPeriod.fromKey('2026-12', 1).end, d(2026, 12, 31));
    });
  });

  group('start day 3 (internship example)', () {
    test('key 2026-11 covers Nov 3 to Dec 2', () {
      final p = BudgetPeriod.fromKey('2026-11', 3);
      expect(p.start, d(2026, 11, 3));
      expect(p.end, d(2026, 12, 2));
    });

    test('a date before the start day belongs to last month\'s key', () {
      expect(BudgetPeriod.containing(d(2026, 12, 2), 3).key, '2026-11');
      expect(BudgetPeriod.containing(d(2026, 12, 3), 3).key, '2026-12');
    });

    test('boundary days', () {
      final p = BudgetPeriod.fromKey('2026-11', 3);
      expect(p.contains(d(2026, 11, 3)), isTrue);
      expect(p.contains(d(2026, 12, 2)), isTrue);
      expect(p.contains(d(2026, 11, 2)), isFalse);
      expect(p.contains(d(2026, 12, 3)), isFalse);
    });

    test('time of day does not matter', () {
      final p = BudgetPeriod.fromKey('2026-11', 3);
      expect(p.contains(DateTime.utc(2026, 12, 2, 23, 59, 59)), isTrue);
      expect(p.contains(DateTime(2026, 11, 3, 0, 0, 1)), isTrue);
    });
  });

  group('year rollover', () {
    test('December next() is January of the next year', () {
      final dec = BudgetPeriod.fromKey('2026-12', 3);
      expect(dec.end, d(2027, 1, 2));
      final jan = dec.next();
      expect(jan.key, '2027-01');
      expect(jan.start, d(2027, 1, 3));
    });

    test('January previous() is December of the year before', () {
      final dec = BudgetPeriod.fromKey('2027-01', 1).previous();
      expect(dec.key, '2026-12');
      expect(dec.start, d(2026, 12, 1));
      expect(dec.end, d(2026, 12, 31));
    });

    test('Jan 2 with start day 3 belongs to the December period', () {
      expect(BudgetPeriod.containing(d(2027, 1, 2), 3).key, '2026-12');
    });
  });

  group('February', () {
    test('normal year ends Feb 28 with start day 1', () {
      expect(BudgetPeriod.fromKey('2027-02', 1).end, d(2027, 2, 28));
    });

    test('leap year ends Feb 29 with start day 1', () {
      expect(BudgetPeriod.fromKey('2028-02', 1).end, d(2028, 2, 29));
    });

    test('January period with start day 28 ends Feb 27', () {
      expect(BudgetPeriod.fromKey('2027-01', 28).end, d(2027, 2, 27));
    });

    test('February period with start day 28 runs to Mar 27', () {
      final p = BudgetPeriod.fromKey('2027-02', 28);
      expect(p.start, d(2027, 2, 28));
      expect(p.end, d(2027, 3, 27));
      expect(BudgetPeriod.containing(d(2028, 2, 29), 28).key, '2028-02');
    });
  });

  group('navigation and validation', () {
    test('next and previous are inverses and periods touch', () {
      final p = BudgetPeriod.fromKey('2026-11', 3);
      expect(p.next().previous(), p);
      expect(p.next().start, p.end.add(const Duration(days: 1)));
    });

    test('fromKey round-trips through containing', () {
      final p = BudgetPeriod.fromKey('2026-05', 15);
      expect(BudgetPeriod.containing(p.start, 15), p);
      expect(BudgetPeriod.containing(p.end, 15), p);
    });

    test('rejects bad keys and start days', () {
      expect(() => BudgetPeriod.fromKey('2026-13', 1), throwsFormatException);
      expect(() => BudgetPeriod.fromKey('2026-1', 1), throwsFormatException);
      expect(() => BudgetPeriod.fromKey('2026-11', 0), throwsRangeError);
      expect(() => BudgetPeriod.fromKey('2026-11', 29), throwsRangeError);
    });
  });

  group('key helpers', () {
    test('addMonths moves forward and back across years', () {
      expect(BudgetPeriod.addMonths('2026-01', -2), '2025-11');
      expect(BudgetPeriod.addMonths('2026-11', 2), '2027-01');
      expect(BudgetPeriod.addMonths('2026-11', 0), '2026-11');
      expect(BudgetPeriod.addMonths('2026-11', -24), '2024-11');
    });

    test('monthsBetween counts months across years, negative backwards', () {
      expect(BudgetPeriod.monthsBetween('2026-09', '2026-11'), 2);
      expect(BudgetPeriod.monthsBetween('2024-11', '2026-11'), 24);
      expect(BudgetPeriod.monthsBetween('2026-11', '2026-11'), 0);
      expect(BudgetPeriod.monthsBetween('2027-01', '2026-12'), -1);
    });

    test('nextKey rolls over the year', () {
      expect(BudgetPeriod.nextKey('2026-11'), '2026-12');
      expect(BudgetPeriod.nextKey('2026-12'), '2027-01');
    });

    test('bad keys are refused', () {
      expect(() => BudgetPeriod.nextKey('2026-13'), throwsFormatException);
      expect(
        () => BudgetPeriod.monthsBetween('26-11', '2026-11'),
        throwsFormatException,
      );
    });
  });
}
