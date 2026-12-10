import 'package:trakki/domain/domain.dart';

/// Default settings with a ₱500 daily rate.
final testSettings = BudgetSettings.defaults().copyWith(
  defaultDailyRate: () => 50000,
);

/// A calculated month for domain tests, built the same way the app builds
/// one. Starts from the settings defaults; pass [inputs] to change them.
MonthView monthView(
  int year,
  int month, {
  BudgetSettings? settings,
  MonthInputs Function(MonthInputs defaults)? inputs,
  List<Entry> entries = const [],
}) {
  final s = settings ?? testSettings;
  final span = monthSpanFor(
    year: year,
    month: month,
    internshipStart: s.internshipStart,
    internshipEnd: s.internshipEnd,
  );
  final defaults = MonthInputs.defaultsFor(span, s);
  return buildMonthView(
    MonthRecord(
      id: year * 100 + month,
      year: year,
      month: month,
      inputs: inputs == null ? defaults : inputs(defaults),
    ),
    s,
    entries,
  );
}

/// One entry of [amount] centavos in [category], dated in that month.
Entry spent(
  BudgetCategory category,
  int amount, {
  int year = 2026,
  int month = 11,
}) => Entry(
  category: category,
  date: DateTime.utc(year, month, 5),
  note: '',
  amount: amount,
);

/// Every month of the default internship, Nov 2026 to May 2027.
List<MonthView> internshipMonths({
  Map<int, List<Entry>> entriesByMonth = const {},
}) => [
  for (final (y, m) in [
    (2026, 11),
    (2026, 12),
    (2027, 1),
    (2027, 2),
    (2027, 3),
    (2027, 4),
    (2027, 5),
  ])
    monthView(y, m, entries: entriesByMonth[m] ?? const []),
];
