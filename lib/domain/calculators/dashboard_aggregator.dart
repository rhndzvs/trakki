import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/category.dart';
import '../models/category_order.dart';
import 'dashboard_range.dart';
import 'period_summary.dart';
import 'period_summary_batch.dart';

/// One category's numbers over the whole range.
class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.actual,
    required this.budget,
    required this.shareBasisPoints,
  });

  final Category category;

  /// Spent (spending), saved (savings), or rate × units (rate × quantity).
  final Money actual;

  /// [actual] as a share of every category's actual, savings included
  /// (10000 = 100%). Rounded down, so the shares never add up to more than
  /// 100%. Zero when nothing was spent or saved.
  final int shareBasisPoints;

  /// Allocated, or the target for savings (leftover included).
  final Money budget;
}

/// One spending category's actual in each period of the range.
class CategorySeries {
  const CategorySeries({required this.category, required this.values});

  final Category category;
  final List<Money> values;
}

/// One range's totals and series. Every number comes from the periods'
/// [PeriodSummary]s; nothing here does income or allocation math.
class DashboardSummary {
  const DashboardSummary({
    required this.hasAnyData,
    required this.firstActiveKey,
    required this.periods,
    required this.totalIncome,
    required this.totalSpent,
    required this.totalSaved,
    required this.categoryTotals,
    required this.incomeSeries,
    required this.spendingSeries,
    required this.savedCumulative,
    required this.targetCumulative,
    required this.hasSavingsCategory,
  });

  /// False when no period up to today has income or a transaction.
  final bool hasAnyData;
  final String? firstActiveKey;

  /// The resolved range, oldest first. Empty when the range ends before
  /// the first active period.
  final List<BudgetPeriod> periods;

  final Money totalIncome;

  /// Spending and rate × quantity categories. Never savings.
  final Money totalSpent;
  final Money totalSaved;

  /// In `sortOrder`, archived categories last.
  final List<CategoryTotal> categoryTotals;

  /// One value per period in [periods]; zero for inactive periods.
  final List<Money> incomeSeries;

  /// Spending and rate × quantity categories only, in `sortOrder`.
  final List<CategorySeries> spendingSeries;
  final List<Money> savedCumulative;
  final List<Money> targetCumulative;

  /// Whether any period in the range has a savings category.
  final bool hasSavingsCategory;
}

abstract final class DashboardAggregator {
  /// [results] are the loaded periods, oldest first and none after today's
  /// period ([currentKey]). They may start before the range: the first
  /// active period is found among all of them.
  static DashboardSummary summarize({
    required List<PeriodResult> results,
    required DashboardRange range,
    required String currentKey,
  }) {
    final loaded = [
      for (final r in results)
        if (r.period.key.compareTo(currentKey) <= 0) r,
    ];
    final firstActive = loaded.where((r) => r.isActive).firstOrNull;
    final keys = range.resolve(
      currentKey: currentKey,
      firstActiveKey: firstActive?.period.key,
    );
    final byKey = {for (final r in loaded) r.period.key: r};
    final inRange = [for (final k in keys) ?byKey[k]];

    final categories = _categoriesIn(inRange);
    final active = inRange.where((r) => r.isActive).toList();

    Money sum(Iterable<Money> values) =>
        values.fold(Money.zero, (a, b) => a + b);

    Iterable<CategoryLine> linesOf(PeriodResult r) => r.summary.lines;

    bool isSpending(Category c) => c.kind != CategoryKind.savings;

    final actuals = {
      for (final c in categories)
        c.id: sum([
          for (final r in active)
            for (final l in linesOf(r))
              if (l.category.id == c.id) l.actual,
        ]),
    };
    final allActuals = sum(actuals.values);

    final totals = [
      for (final c in categories)
        CategoryTotal(
          category: c,
          actual: actuals[c.id]!,
          shareBasisPoints: allActuals.isZero
              ? 0
              : actuals[c.id]!.basisPointsOf(allActuals),
          budget: sum([
            for (final r in active)
              for (final l in linesOf(r))
                if (l.category.id == c.id) l.target ?? l.allocated,
          ]),
        ),
    ];

    Money valueFor(PeriodResult r, Money Function(PeriodSummary s) pick) =>
        r.isActive ? pick(r.summary) : Money.zero;

    List<Money> cumulative(List<Money> values) {
      var running = Money.zero;
      return [for (final v in values) running = running + v];
    }

    return DashboardSummary(
      hasAnyData: firstActive != null,
      firstActiveKey: firstActive?.period.key,
      periods: [for (final r in inRange) r.period],
      totalIncome: sum([for (final r in active) r.summary.totalIncome]),
      totalSpent: sum([for (final r in active) r.summary.totalSpent]),
      totalSaved: sum([
        for (final t in totals)
          if (!isSpending(t.category)) t.actual,
      ]),
      categoryTotals: totals,
      incomeSeries: [
        for (final r in inRange) valueFor(r, (s) => s.totalIncome),
      ],
      spendingSeries: [
        for (final c in categories)
          if (isSpending(c))
            CategorySeries(
              category: c,
              values: [
                for (final r in inRange) valueFor(r, (s) => _actualOf(s, c.id)),
              ],
            ),
      ],
      savedCumulative: cumulative([
        for (final r in inRange) valueFor(r, (s) => _savings(s).actual),
      ]),
      targetCumulative: cumulative([
        for (final r in inRange) valueFor(r, (s) => _savings(s).target),
      ]),
      hasSavingsCategory: categories.any((c) => c.kind == CategoryKind.savings),
    );
  }

  /// Every category any period in range shows (`PeriodCategories.forPeriod`
  /// decided which), active ones in `sortOrder`, then archived ones.
  static List<Category> _categoriesIn(List<PeriodResult> results) {
    final byId = <String, Category>{};
    for (final r in results) {
      for (final l in r.summary.lines) {
        byId[l.category.id] = l.category;
      }
    }
    int order(Category a, Category b) {
      if (a.archived != b.archived) {
        return a.archived ? 1 : -1;
      }
      return compareCategories(a, b);
    }

    return byId.values.toList()..sort(order);
  }

  static Money _actualOf(PeriodSummary s, String categoryId) => s.lines
      .where((l) => l.category.id == categoryId)
      .fold(Money.zero, (a, l) => a + l.actual);

  static ({Money actual, Money target}) _savings(PeriodSummary s) {
    var actual = Money.zero;
    var target = Money.zero;
    for (final l in s.lines) {
      if (l.category.kind == CategoryKind.savings) {
        actual = actual + l.actual;
        target = target + (l.target ?? l.allocated);
      }
    }
    return (actual: actual, target: target);
  }
}
