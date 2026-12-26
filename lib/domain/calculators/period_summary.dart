import '../../core/money/money.dart';
import '../models/category.dart';
import '../models/income_source.dart';
import '../models/period_income.dart';
import 'category_status_calculator.dart';

/// One income source's numbers for a period.
class IncomeLine {
  const IncomeLine({
    required this.source,
    required this.entry,
    required this.income,
  });

  final IncomeSource source;

  /// This period's pay amount and workdays. Null when the source has no
  /// entry for the period.
  final PeriodIncome? entry;

  /// What the source is expected to pay this period (`IncomeCalculator`).
  final Money income;
}

/// One category's numbers for a period.
class CategoryLine {
  const CategoryLine({
    required this.category,
    required this.allocated,
    required this.actual,
    required this.remaining,
    required this.status,
    this.hasAllocation = true,
    this.target,
    this.progressBasisPoints,
  });

  final Category category;

  /// From the allocation alone. Zero when the category has none.
  final Money allocated;

  /// False when the category has no allocation in this period ("Not set"),
  /// as opposed to an allocation of zero.
  final bool hasAllocation;

  /// Savings only: allocated plus any unallocated bonus. Null otherwise.
  final Money? target;

  final Money actual;

  /// Target (savings) or allocated (others) minus actual. Can be negative.
  final Money remaining;

  /// Actual against target (savings) or allocated (others). Not clamped.
  /// Null when that base is zero.
  final int? progressBasisPoints;

  final CategoryStatus status;

  /// No allocation this period, and nothing to show progress against.
  bool get isNotSet =>
      !hasAllocation && (target ?? allocated).isZero && actual.isZero;
}

/// Everything the Budget screen shows for one period.
class PeriodSummary {
  const PeriodSummary({
    required this.totalIncome,
    required this.totalAllocated,
    required this.unallocated,
    required this.isOverAllocated,
    required this.overAllocatedBy,
    required this.lines,
    this.incomeLines = const [],
    this.oneOffIncome = Money.zero,
    this.receivedIncome = Money.zero,
  });

  /// What the plan uses: the sources' expected income plus [oneOffIncome].
  final Money totalIncome;

  /// What really came in: received pay plus [oneOffIncome]. Only for Home.
  /// Never add it to [totalIncome], which already expects the same pay.
  final Money receivedIncome;

  /// One per source that has an entry for the period, archived or not. A
  /// source has entries only from its first to its last period. In the
  /// order the sources were given.
  final List<IncomeLine> incomeLines;

  /// Income transactions in the period that are not received pay. Already
  /// part of [totalIncome].
  final Money oneOffIncome;

  final Money totalAllocated;

  /// Income minus the rounded allocations. Never below zero unless the plan
  /// is over-allocated; then it may differ from [overAllocatedBy] by a few
  /// centavos of rounding, so error messages use [overAllocatedBy].
  final Money unallocated;
  final bool isOverAllocated;

  /// Zero when not over-allocated.
  final Money overAllocatedBy;

  /// One per category, in sort order.
  final List<CategoryLine> lines;

  /// What was spent: every line except savings, because saving is not
  /// spending. The one definition of "Total spent" and Balance's expenses.
  Money get totalSpent => lines
      .where((l) => l.category.kind != CategoryKind.savings)
      .fold(Money.zero, (sum, l) => sum + l.actual);

  /// Whether the totals say anything yet: the period has a source entry,
  /// income, or an allocated amount. Otherwise every total is zero.
  ///
  /// A source entry counts even at zero, so the totals do not appear (and
  /// push the fields down) while the user types the first workdays.
  bool get hasTotals =>
      incomeLines.isNotEmpty ||
      totalIncome.isPositive ||
      totalAllocated.isPositive;
}
