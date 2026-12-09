import '../domain/domain.dart';

/// Last line of defense before writing. The UI validates first and shows
/// friendly messages; these throw only if invalid data slips through.
void checkInputs(MonthInputs i) {
  if ((i.dailyRate ?? 0) < 0 || i.internshipDays < 0 || i.onsiteDays < 0) {
    throw ArgumentError('Month values cannot be negative');
  }
  for (final p in [i.savingsPct, i.wantsPct, i.familyPct]) {
    if (p < 0 || p > 100) throw ArgumentError('Percentages must be 0 to 100');
  }
}

void checkEntry(Entry e) {
  if (e.category == BudgetCategory.commute) {
    throw ArgumentError('Commute is computed, not itemized');
  }
  if (e.amount < 0) throw ArgumentError('Amount cannot be negative');
}
