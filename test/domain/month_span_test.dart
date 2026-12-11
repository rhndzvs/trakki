import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

void main() {
  MonthSpan span(DateTime start, DateTime end) =>
      MonthSpan(year: start.year, month: start.month, start: start, end: end);

  test('dayCount counts calendar days, weekends included', () {
    expect(
      span(DateTime(2026, 11, 3), DateTime(2026, 11, 30)).dayCount,
      28,
    ); // Nov 3–30
    expect(span(DateTime(2027, 2), DateTime(2027, 2, 28)).dayCount, 28);
    expect(span(DateTime(2027, 5), DateTime(2027, 5, 3)).dayCount, 3);
  });

  test('keeps dates only', () {
    final s = span(DateTime(2026, 11, 3, 15, 30), DateTime(2026, 11, 30, 8));
    expect(s.start, DateTime.utc(2026, 11, 3));
    expect(s.end, DateTime.utc(2026, 11, 30));
  });
}
