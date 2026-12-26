import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trakki/core/utils/clock.dart';
import 'package:trakki/core/utils/date_only.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/calculators/dashboard_aggregator.dart';
import 'package:trakki/domain/calculators/dashboard_range.dart';
import 'package:trakki/domain/calculators/period_summary_batch.dart';
import 'package:trakki/domain/models/budget_period.dart';

/// The periods the seeded test data covers. Its start day is 3.
const List<String> seededKeys = ['2026-09', '2026-10', '2026-11'];

/// Every number Budget and Home show, for every seeded period, as text.
///
/// `test/fixtures/v1/screen_numbers_v1.txt` was written by this format with
/// the schema 1 app, so changing the format breaks the migration test.
Future<String> screenNumbers(
  ProviderContainer c,
  Clock clock, {
  List<String> keys = seededKeys,
}) async {
  final from = DateTime.utc(2026, 1, 1);
  final to = DateTime.utc(2026, 12, 31);
  final results = PeriodSummaryBatch.build(
    periods: [for (final k in keys) BudgetPeriod.fromKey(k, 3)],
    today: DateOnly.today(clock),
    categories: await c.read(categoryRepositoryProvider).watchAll().first,
    sources: await c.read(incomeSourceRepositoryProvider).watchAll().first,
    allocations: await c
        .read(allocationRepositoryProvider)
        .watchInKeyRange('2026-01', '2026-12')
        .first,
    periodIncomes: await c
        .read(periodIncomeRepositoryProvider)
        .watchInKeyRange('2026-01', '2026-12')
        .first,
    periodBudgets: await c
        .read(periodBudgetRepositoryProvider)
        .watchInKeyRange('2026-01', '2026-12')
        .first,
    transactions: await c
        .read(transactionRepositoryProvider)
        .watchInRange(from, to)
        .first,
  );
  final out = StringBuffer();
  for (final r in results) {
    final s = r.summary;
    out.writeln(
      '${r.period.key} income ${s.totalIncome} oneOff ${s.oneOffIncome} '
      'allocated ${s.totalAllocated} left ${s.unallocated} '
      'over ${s.overAllocatedBy} tx ${r.transactionCount}',
    );
    for (final i in s.incomeLines) {
      out.writeln('  source ${i.source.name} ${i.income}');
    }
    for (final l in s.lines) {
      out.writeln(
        '  ${l.category.name} ${l.allocated} target ${l.target} '
        'actual ${l.actual} remaining ${l.remaining} ${l.status}',
      );
    }
  }
  for (final range in const [AllTimeRange(), ThisPeriodRange()]) {
    final d = DashboardAggregator.summarize(
      results: results,
      range: range,
      currentKey: '2026-11',
    );
    out.writeln(
      'overview $range income ${d.totalIncome} spent ${d.totalSpent} '
      'saved ${d.totalSaved} periods ${d.periods.length}',
    );
    for (final t in d.categoryTotals) {
      out.writeln('  ${t.category.name} ${t.actual} / ${t.budget}');
    }
  }
  return out.toString();
}
