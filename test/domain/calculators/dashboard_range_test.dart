import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/calculators/dashboard_range.dart';

void main() {
  const current = '2026-11';

  List<String> resolve(DashboardRange r, String? first) =>
      r.resolve(currentKey: current, firstActiveKey: first);

  group('resolve', () {
    test('This period', () {
      expect(resolve(const ThisPeriodRange(), '2025-01'), [current]);
    });

    test('Last 3 and Last 6 end on today\'s period', () {
      expect(resolve(const LastPeriodsRange(3), '2025-01'), [
        '2026-09',
        '2026-10',
        '2026-11',
      ]);
      expect(resolve(const LastPeriodsRange(6), '2025-01'), hasLength(6));
    });

    test('never before the first active period', () {
      expect(resolve(const LastPeriodsRange(6), '2026-10'), [
        '2026-10',
        '2026-11',
      ]);
      expect(resolve(const AllTimeRange(), '2026-02'), hasLength(10));
    });

    test('crosses a year', () {
      expect(
        const LastPeriodsRange(3)
            .resolve(currentKey: '2027-01', firstActiveKey: '2020-01'),
        ['2026-11', '2026-12', '2027-01'],
      );
    });

    test('nothing active: empty', () {
      expect(resolve(const AllTimeRange(), null), isEmpty);
    });

    test('a custom range is clamped to today\'s period', () {
      expect(
        resolve(
          const CustomRange(fromKey: '2026-10', toKey: '2027-02'),
          '2026-01',
        ),
        ['2026-10', '2026-11'],
      );
    });
  });

  group('custom range', () {
    test('validation', () {
      expect(
        const CustomRange(
          fromKey: '2026-10',
          toKey: '2026-11',
        ).validate(current),
        isNull,
      );
      expect(
        const CustomRange(
          fromKey: '2026-11',
          toKey: '2026-10',
        ).validate(current),
        DashboardRangeError.fromAfterTo,
      );
      // 24 back is allowed, 25 is not.
      expect(
        const CustomRange(
          fromKey: '2024-11',
          toKey: '2026-11',
        ).validate(current),
        isNull,
      );
      expect(
        const CustomRange(
          fromKey: '2024-10',
          toKey: '2026-11',
        ).validate(current),
        DashboardRangeError.fromTooFarBack,
      );
      expect(
        const CustomRange(
          fromKey: '2026-11',
          toKey: '2026-12',
        ).validate(current),
        DashboardRangeError.toInFuture,
      );
    });

    test('clamped into bounds, From never after To', () {
      expect(
        const CustomRange(
          fromKey: '2020-01',
          toKey: '2027-05',
        ).clamped(current),
        const CustomRange(fromKey: '2024-11', toKey: '2026-11'),
      );
      // Both after today (the start day moved today's key back).
      expect(
        const CustomRange(
          fromKey: '2026-12',
          toKey: '2026-12',
        ).clamped(current),
        const CustomRange(fromKey: '2026-11', toKey: '2026-11'),
      );
    });
  });
}
