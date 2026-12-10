import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

import '../helpers/month_views.dart';

void main() {
  final months = internshipMonths(); // Nov 2026 – May 2027

  String nameOf(MonthView m) => '${m.record.year}-${m.record.month}';
  String pick(List<MonthView> list, DateTime today, [int? picked]) =>
      nameOf(list[selectedMonthIndex(list, today, picked)]);

  group('default month', () {
    test('the current month when it is part of the internship', () {
      expect(pick(months, DateTime(2026, 12, 10)), '2026-12');
      expect(pick(months, DateTime(2027, 5, 1)), '2027-5');
    });

    test('before the internship: the first month', () {
      expect(pick(months, DateTime(2026, 6, 1)), '2026-11');
    });

    test('after the internship: the last month', () {
      expect(pick(months, DateTime(2028, 1, 1)), '2027-5');
    });

    test('a month kept from old dates is not the default', () {
      // October 2026 is stored but no longer part of the internship.
      final october = monthView(2026, 10);
      expect(october.insideInternship, isFalse);
      final list = sortedByMonth([october, ...months]);
      expect(pick(list, DateTime(2026, 10, 15)), '2026-11');
    });

    test('with only old months, the nearest of those', () {
      final list = [monthView(2025, 1), monthView(2025, 3)];
      expect(pick(list, DateTime(2026, 12, 1)), '2025-3');
    });

    test('an empty list has no default', () {
      expect(defaultMonthIndex(const [], DateTime(2026, 12, 1)), -1);
      expect(chooseMonth(const [], DateTime(2026, 12, 1), null), isNull);
    });
  });

  group('picked month', () {
    test('a picked month wins over the default', () {
      expect(
        pick(months, DateTime(2026, 12, 10), monthOrdinal(2027, 3)),
        '2027-3',
      );
    });

    test('a picked month that no longer exists falls back to the default', () {
      expect(
        pick(months, DateTime(2026, 12, 10), monthOrdinal(2030, 1)),
        '2026-12',
      );
    });
  });

  group('choice', () {
    test('sorts any order and knows its neighbors', () {
      final c = chooseMonth(months.reversed, DateTime(2026, 12, 10), null)!;
      expect(nameOf(c.month), '2026-12');
      expect(nameOf(c.previous!), '2026-11');
      expect(nameOf(c.next!), '2027-1');
    });

    test('no previous at the first month, no next at the last', () {
      final first = chooseMonth(months, DateTime(2026, 1, 1), null)!;
      expect(first.previous, isNull);
      final last = chooseMonth(months, DateTime(2029, 1, 1), null)!;
      expect(last.next, isNull);
    });

    test("carries the month's split", () {
      final c = chooseMonth(months, DateTime(2026, 12, 10), null)!;
      expect(c.split.allowance, c.month.budget.monthlyAllowance);
    });
  });

  group('quick-add month', () {
    String start(DateTime today, {int? open}) =>
        nameOf(months[quickAddMonthIndex(months, today, openMonthId: open)]);

    test('the month on screen when one is open', () {
      expect(start(DateTime(2026, 12, 10), open: 202702), '2027-2');
    });

    test('otherwise the default month for today', () {
      expect(start(DateTime(2026, 12, 10)), '2026-12');
      expect(start(DateTime(2027, 9, 1)), '2027-5');
    });

    test('an unknown open month falls back to the default', () {
      expect(start(DateTime(2026, 12, 10), open: 999), '2026-12');
    });

    test('-1 when there are no months', () {
      expect(quickAddMonthIndex(const [], DateTime(2026, 12, 10)), -1);
    });
  });
}
