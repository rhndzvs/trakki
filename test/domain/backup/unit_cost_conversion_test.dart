import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/utils/date_only.dart';
import 'package:trakki/domain/backup/unit_cost_conversion.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/validators/transaction_validator.dart';

void main() {
  final today = DateTime.utc(2026, 11, 20);

  UnitCostExpense? convert({
    String key = '2026-10',
    int? units = 8,
    int? rate = 22000,
    String? label = 'onsite day',
    int startDay = 3,
    DateTime? on,
  }) => UnitCostConversion.expenseFor(
    periodKey: key,
    units: units,
    rateMinor: rate,
    unitLabel: label,
    startDay: startDay,
    today: on ?? today,
  );

  test('the amount is rate × quantity, to the centavo', () {
    expect(convert()!.amountMinor, 176000);
    expect(convert(units: 31, rate: 19999)!.amountMinor, 619969);
  });

  group('no expense', () {
    test('for a quantity or rate that is zero or missing', () {
      expect(convert(units: 0), isNull);
      expect(convert(units: null), isNull);
      expect(convert(rate: 0), isNull);
      expect(convert(rate: null), isNull);
    });

    test('for a period that has not started', () {
      expect(convert(key: '2026-12'), isNull);
      // Nov 20 with start day 28: November starts in eight days.
      expect(convert(key: '2026-11', startDay: 28), isNull);
      expect(convert(key: '2026-10', startDay: 28), isNotNull);
    });
  });

  group('the date', () {
    test('of a past period is the 28th of its month', () {
      expect(convert()!.occurredOn, '2026-10-28');
      expect(convert(key: '2026-02', startDay: 1)!.occurredOn, '2026-02-28');
    });

    test("of today's period is its first day", () {
      expect(convert(key: '2026-11')!.occurredOn, '2026-11-03');
      expect(
        convert(key: '2026-11', on: DateTime.utc(2026, 11, 3))!.occurredOn,
        '2026-11-03',
      );
    });

    test('is right when the period crosses the year', () {
      final january = DateTime.utc(2027, 1, 2);
      expect(convert(key: '2026-12', on: january)!.occurredOn, '2026-12-03');
      final later = DateTime.utc(2027, 1, 3);
      expect(convert(key: '2026-12', on: later)!.occurredOn, '2026-12-28');
    });

    test('is always inside its period and never in the future', () {
      for (final startDay in [1, 3, 15, 28]) {
        for (var i = 0; i < 400; i++) {
          final now = DateTime.utc(2026, 1, 1 + i);
          for (final key in ['2025-12', '2026-02', '2026-12']) {
            final expense = convert(key: key, startDay: startDay, on: now);
            final period = BudgetPeriod.fromKey(key, startDay);
            expect(expense == null, period.start.isAfter(now));
            if (expense != null) {
              final date = DateOnly.parseIso(expense.occurredOn);
              expect(period.contains(date), isTrue, reason: '$key $now');
              expect(date.isAfter(now), isFalse, reason: '$key $now');
            }
          }
        }
      }
    });

    test('of a past period stays in it for every other start day', () {
      final date = DateOnly.parseIso(convert()!.occurredOn);
      for (var day = 1; day <= 28; day++) {
        expect(BudgetPeriod.fromKey('2026-10', day).contains(date), isTrue);
      }
    });
  });

  test('the note says the quantity and the rate', () {
    expect(convert()!.note, '8 onsite days × 220.00');
    expect(convert(units: 1)!.note, '1 onsite day × 220.00');
    expect(convert(label: null)!.note, '8 × 220.00');
    expect(convert(label: '  ')!.note, '8 × 220.00');
    expect(convert(rate: 123456)!.note, '8 onsite days × 1,234.56');
  });

  test('the longest unit name still gives a note the app accepts', () {
    final note = convert(
      units: 31,
      rate: 999999999999,
      label: 'x' * UnitCostConversion.maxUnitLabelLength,
    )!.note;
    expect(note.length, lessThanOrEqualTo(TransactionValidator.maxNoteLength));
  });
}
