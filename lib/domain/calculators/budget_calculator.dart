import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../models/category.dart';
import '../models/category_order.dart';
import '../models/period_budget.dart';

/// Allocated amounts, unallocated, and the savings target (PRD.md 6.4).
///
/// Every method takes the [periodKey] and only uses allocations for that
/// period, so a caller that passes several periods can never double-count.
abstract final class BudgetCalculator {
  static Money allocatedAmount(Allocation allocation, Money totalIncome) =>
      switch (allocation.mode) {
        AllocationMode.percent => totalIncome.percent(allocation.value),
        AllocationMode.fixed => Money(allocation.value),
      };

  /// The category's allocation for the period, or null if it has none.
  static Allocation? allocationFor(
    String categoryId,
    String periodKey,
    List<Allocation> allocations,
  ) {
    for (final a in allocations) {
      if (a.categoryId == categoryId && a.periodKey == periodKey) {
        return a;
      }
    }
    return null;
  }

  /// Zero when the category has no allocation in the period.
  static Money allocatedFor(
    String categoryId,
    String periodKey,
    List<Allocation> allocations,
    Money totalIncome,
  ) {
    final allocation = allocationFor(categoryId, periodKey, allocations);
    return allocation == null
        ? Money.zero
        : allocatedAmount(allocation, totalIncome);
  }

  static Money totalAllocated(
    String periodKey,
    List<Allocation> allocations,
    Money totalIncome,
  ) {
    var total = Money.zero;
    for (final a in allocations) {
      if (a.periodKey == periodKey) {
        total += allocatedAmount(a, totalIncome);
      }
    }
    return total;
  }

  /// Income minus the rounded allocations: the plain difference. Each
  /// allocation is rounded on its own, so this can drift by a centavo or so.
  /// Screens show [displayUnallocated] instead.
  static Money unallocated(Money totalIncome, Money totalAllocated) =>
      totalIncome - totalAllocated;

  /// [raw] from [unallocated], clamped at zero when the plan is not
  /// over-allocated. Rounding drift must never show as negative money on a
  /// valid plan. When the plan is over, [raw] is returned as is; the exact
  /// excess is [overAllocatedBy].
  static Money displayUnallocated(Money raw, {required bool isOverAllocated}) =>
      !isOverAllocated && raw.isNegative ? Money.zero : raw;

  /// Whether the exact plan, before any rounding, is more than income.
  ///
  /// A plan whose percentages add up to 100% or less with no fixed amounts is
  /// never flagged, whatever the income.
  static bool isOverAllocated(
    String periodKey,
    List<Allocation> allocations,
    Money totalIncome,
  ) => _exactExcess(periodKey, allocations, totalIncome) > 0;

  /// How much the exact plan exceeds income, rounded up to whole centavos.
  /// Zero when it does not exceed income.
  static Money overAllocatedBy(
    String periodKey,
    List<Allocation> allocations,
    Money totalIncome,
  ) {
    final excess = _exactExcess(periodKey, allocations, totalIncome);
    if (excess <= 0) {
      return Money.zero;
    }
    return Money((excess + _basisPointsPerWhole - 1) ~/ _basisPointsPerWhole);
  }

  static const int _basisPointsPerWhole = 10000;

  /// Exact plan minus income, in ten-thousandths of a centavo, so nothing is
  /// rounded before the comparison:
  ///
  ///   fixed×10000 + income×percentBasisPoints − income×10000
  ///
  /// Integer math only. Stays inside 64-bit range for any realistic budget
  /// (income × total basis points below about 9.2e18).
  static int _exactExcess(
    String periodKey,
    List<Allocation> allocations,
    Money totalIncome,
  ) {
    var fixedMinor = 0;
    var percentBasisPoints = 0;
    for (final a in allocations) {
      if (a.periodKey != periodKey) {
        continue;
      }
      switch (a.mode) {
        case AllocationMode.fixed:
          fixedMinor += a.value;
        case AllocationMode.percent:
          percentBasisPoints += a.value;
      }
    }
    final income = totalIncome.minor;
    return fixedMinor * _basisPointsPerWhole +
        income * percentBasisPoints -
        income * _basisPointsPerWhole;
  }

  /// The first savings category in display order ([compareCategories]), or
  /// null if there is none. Only this one receives the unallocated bonus.
  /// The full order (not sort order alone) decides ties, so the bonus never
  /// depends on the order the list was read in.
  static Category? bonusSavingsCategory(List<Category> categories) {
    Category? first;
    for (final c in categories) {
      if (c.kind != CategoryKind.savings) {
        continue;
      }
      if (first == null || compareCategories(c, first) < 0) {
        first = c;
      }
    }
    return first;
  }

  /// The category's allocated amount, plus unallocated when the period says
  /// to add it to savings (null budget means the default, on), there is a
  /// positive amount left, and [category] is the first savings category.
  static Money savingsTarget({
    required Category category,
    required String periodKey,
    required List<Category> categories,
    required List<Allocation> allocations,
    required Money totalIncome,
    required PeriodBudget? periodBudget,
  }) {
    final allocated = allocatedFor(
      category.id,
      periodKey,
      allocations,
      totalIncome,
    );
    final addUnallocated = periodBudget?.addUnallocatedToSavings ?? true;
    if (!addUnallocated ||
        bonusSavingsCategory(categories)?.id != category.id) {
      return allocated;
    }
    final left = unallocated(
      totalIncome,
      totalAllocated(periodKey, allocations, totalIncome),
    );
    return left.isPositive ? allocated + left : allocated;
  }
}
