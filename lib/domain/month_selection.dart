import 'budget_split.dart';
import 'month_view.dart';

/// Months counted from year 0, so months can be compared and subtracted.
int monthOrdinal(int year, int month) => year * 12 + (month - 1);

/// [views] sorted oldest first.
List<MonthView> sortedByMonth(Iterable<MonthView> views) => [...views]
  ..sort(
    (a, b) => monthOrdinal(
      a.record.year,
      a.record.month,
    ).compareTo(monthOrdinal(b.record.year, b.record.month)),
  );

/// Which of [months] (oldest first) to show when nothing was picked: the
/// month [today] falls in if it is part of the internship, otherwise the
/// internship month nearest to it (the earlier one on a tie). Months kept
/// from old internship dates are only used if there is nothing else.
/// Returns -1 for an empty list.
int defaultMonthIndex(List<MonthView> months, DateTime today) {
  if (months.isEmpty) return -1;
  final candidates = months.any((m) => m.insideInternship)
      ? [
          for (var i = 0; i < months.length; i++)
            if (months[i].insideInternship) i,
        ]
      : [for (var i = 0; i < months.length; i++) i];

  final now = monthOrdinal(today.year, today.month);
  int distance(int i) =>
      (monthOrdinal(months[i].record.year, months[i].record.month) - now).abs();

  var best = candidates.first;
  for (final i in candidates.skip(1)) {
    if (distance(i) < distance(best)) best = i;
  }
  return best;
}

/// The month to show: the one with [pickedOrdinal] if it still exists,
/// otherwise the default for [today].
int selectedMonthIndex(
  List<MonthView> months,
  DateTime today,
  int? pickedOrdinal,
) {
  if (pickedOrdinal != null) {
    final i = months.indexWhere(
      (m) => monthOrdinal(m.record.year, m.record.month) == pickedOrdinal,
    );
    if (i >= 0) return i;
  }
  return defaultMonthIndex(months, today);
}

/// The month the dashboard donut shows, and its neighbors for switching.
class MonthChoice {
  const MonthChoice({required this.months, required this.index});

  /// Every stored month, oldest first.
  final List<MonthView> months;
  final int index;

  MonthView get month => months[index];
  BudgetSplit get split => budgetSplitOf(month.budget);

  MonthView? get previous => index > 0 ? months[index - 1] : null;
  MonthView? get next => index < months.length - 1 ? months[index + 1] : null;
}

/// The month to show from [views] in any order, or null when there are none.
MonthChoice? chooseMonth(
  Iterable<MonthView> views,
  DateTime today,
  int? pickedOrdinal,
) {
  final months = sortedByMonth(views);
  if (months.isEmpty) return null;
  return MonthChoice(
    months: months,
    index: selectedMonthIndex(months, today, pickedOrdinal),
  );
}

/// Which of [months] (oldest first) a new entry starts on: the month on
/// screen ([openMonthId]) when there is one, otherwise the default month for
/// [today]. Returns -1 for an empty list.
int quickAddMonthIndex(
  List<MonthView> months,
  DateTime today, {
  int? openMonthId,
}) {
  if (openMonthId != null) {
    final i = months.indexWhere((m) => m.record.id == openMonthId);
    if (i >= 0) return i;
  }
  return defaultMonthIndex(months, today);
}
