import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../validators/input_validators.dart';
import 'budget_calculator.dart';

/// What one proposed allocation change would do to a period's plan.
class PlanCheck {
  const PlanCheck({
    required this.amount,
    required this.totalAllocated,
    required this.unallocated,
    required this.isOverAllocated,
    required this.overAllocatedBy,
    required this.wasOverAllocatedBy,
    required this.allowed,
    this.validationError,
  });

  /// The changed category's allocated amount after the change.
  final Money amount;

  final Money totalAllocated;

  /// As the Budget screen would show it (never negative unless over).
  final Money unallocated;
  final bool isOverAllocated;

  /// Exact excess after the change. Error messages use this, never
  /// [unallocated].
  final Money overAllocatedBy;

  /// Exact excess before the change.
  final Money wasOverAllocatedBy;

  /// Whether the change may be saved.
  final bool allowed;

  /// Set when the value itself breaks a rule; then [allowed] is false.
  final ValidationError? validationError;
}

/// Checks a proposed allocation change before it is saved (PRD.md 6.4).
///
/// A change is allowed when the resulting plan is not over-allocated. If
/// the plan is already over (for example because income dropped), a change
/// that makes the excess smaller is also allowed, so the user can fix it
/// step by step. A change that changes nothing is always allowed, so
/// saving only a quantity (onsite days) is never blocked.
abstract final class PlanChecker {
  static PlanCheck check({
    required String periodKey,
    required List<Allocation> allocations,
    required Money totalIncome,
    required String categoryId,
    required AllocationMode mode,
    required int value,
  }) {
    final current = BudgetCalculator.allocationFor(
      categoryId,
      periodKey,
      allocations,
    );
    final proposed = Allocation(
      id: current?.id ?? 'proposed',
      periodKey: periodKey,
      categoryId: categoryId,
      mode: mode,
      value: value,
      units: current?.units,
    );
    final after = [
      for (final a in allocations)
        if (a.periodKey == periodKey && a.categoryId != categoryId) a,
      proposed,
    ];

    final total = BudgetCalculator.totalAllocated(
      periodKey,
      after,
      totalIncome,
    );
    final isOver = BudgetCalculator.isOverAllocated(
      periodKey,
      after,
      totalIncome,
    );
    final overBy = BudgetCalculator.overAllocatedBy(
      periodKey,
      after,
      totalIncome,
    );
    final wasOverBy = BudgetCalculator.overAllocatedBy(
      periodKey,
      allocations,
      totalIncome,
    );
    final error = InputValidators.allocationValue(mode, value);
    final unchanged =
        current != null && current.mode == mode && current.value == value;

    return PlanCheck(
      amount: BudgetCalculator.allocatedAmount(proposed, totalIncome),
      totalAllocated: total,
      unallocated: BudgetCalculator.displayUnallocated(
        BudgetCalculator.unallocated(totalIncome, total),
        isOverAllocated: isOver,
      ),
      isOverAllocated: isOver,
      overAllocatedBy: overBy,
      wasOverAllocatedBy: wasOverBy,
      validationError: error,
      allowed: error == null && (unchanged || !isOver || overBy < wasOverBy),
    );
  }
}
