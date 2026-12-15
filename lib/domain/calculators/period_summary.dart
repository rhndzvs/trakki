import '../../core/money/money.dart';
import '../models/category.dart';
import 'category_status_calculator.dart';

/// One category's numbers for a period.
class CategoryLine {
  const CategoryLine({
    required this.category,
    required this.allocated,
    required this.actual,
    required this.remaining,
    required this.status,
    this.target,
    this.progressBasisPoints,
  });

  final Category category;

  /// From the allocation alone. Zero when the category has none.
  final Money allocated;

  /// Savings only: allocated plus any unallocated bonus. Null otherwise.
  final Money? target;

  final Money actual;

  /// Target (savings) or allocated (others) minus actual. Can be negative.
  final Money remaining;

  /// Actual against target (savings) or allocated (others). Not clamped.
  /// Null when that base is zero.
  final int? progressBasisPoints;

  final CategoryStatus status;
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
  });

  final Money totalIncome;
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
}
