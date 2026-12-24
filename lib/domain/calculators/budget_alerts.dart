import '../../core/money/money.dart';
import 'category_status_calculator.dart';
import 'period_summary.dart';

/// What needs attention in one period: a plan over income, and categories
/// near or over their limit (PRD 6.14).
///
/// Built from the same [PeriodSummary] as the Budget screen and does no
/// budget math of its own, so the two can never disagree.
class BudgetAlerts {
  const BudgetAlerts._({required this.overIncomeBy, required this.lines});

  factory BudgetAlerts.from(PeriodSummary summary) => BudgetAlerts._(
    overIncomeBy: summary.isOverAllocated ? summary.overAllocatedBy : null,
    lines: [
      for (final line in summary.lines)
        if (_needsAttention(line.status)) line,
    ],
  );

  /// How far the plan is over the income. Null when it is not.
  final Money? overIncomeBy;

  /// The period's near-limit and over-budget lines, in the Budget screen's
  /// order.
  final List<CategoryLine> lines;

  int get count => lines.length + (overIncomeBy == null ? 0 : 1);
  bool get isEmpty => count == 0;

  /// Exactly used up is fine, and no savings status is ever a warning here.
  /// Lists every status, so a new one has to be decided on.
  static bool _needsAttention(CategoryStatus status) => switch (status) {
    CategoryStatus.nearLimit || CategoryStatus.over => true,
    CategoryStatus.ok ||
    CategoryStatus.atLimit ||
    CategoryStatus.inProgress ||
    CategoryStatus.behindTarget ||
    CategoryStatus.onTarget => false,
  };
}
