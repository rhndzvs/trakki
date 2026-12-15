import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../models/category.dart';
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

  /// Income minus allocated. Negative means over-allocated. Each allocation is
  /// rounded on its own, so a one-centavo difference lands here.
  static Money unallocated(Money totalIncome, Money totalAllocated) =>
      totalIncome - totalAllocated;

  static bool isOverAllocated(Money unallocated) => unallocated.isNegative;

  /// How much the plan exceeds income. Zero when it does not.
  static Money overAllocatedBy(Money unallocated) =>
      unallocated.isNegative ? -unallocated : Money.zero;

  /// The first savings category by sort order, or null if there is none.
  /// Only this one receives the unallocated bonus.
  static Category? bonusSavingsCategory(List<Category> categories) {
    Category? first;
    for (final c in categories) {
      if (c.kind != CategoryKind.savings) {
        continue;
      }
      if (first == null || c.sortOrder < first.sortOrder) {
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
