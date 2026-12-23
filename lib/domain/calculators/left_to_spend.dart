import '../../core/money/money.dart';
import '../models/category.dart';
import 'period_summary.dart';

enum LeftToSpendState {
  /// The period shows no spending category.
  noCategories,

  /// The period has no income, so no amount can be called left to spend.
  noIncome,

  /// No spending category has a plan above zero, and nothing was spent.
  nothingPlanned,

  /// [LeftToSpend.total] is a real figure, zero included.
  ready,
}

/// What is left of one period's plan across its spending categories
/// (PRD 6.12). Savings and rate × quantity categories never count.
///
/// Built from the same [PeriodSummary] as the Budget screen: each amount is
/// the line's own `remaining`, so the two can never disagree.
class LeftToSpend {
  const LeftToSpend._({
    required this.state,
    required this.total,
    required this.lines,
  });

  factory LeftToSpend.from(PeriodSummary summary) {
    final lines = [
      for (final line in summary.lines)
        if (line.category.kind == CategoryKind.spending) line,
    ];
    final LeftToSpendState state;
    if (lines.isEmpty) {
      state = LeftToSpendState.noCategories;
    } else if (!summary.totalIncome.isPositive) {
      state = LeftToSpendState.noIncome;
    } else if (lines.every((l) => l.allocated.isZero && l.actual.isZero)) {
      state = LeftToSpendState.nothingPlanned;
    } else {
      state = LeftToSpendState.ready;
    }
    return LeftToSpend._(
      state: state,
      total: lines.fold(Money.zero, (sum, line) => sum + line.remaining),
      lines: lines,
    );
  }

  final LeftToSpendState state;

  /// Planned minus spent, over every line. Negative when more was spent
  /// than planned. Show it only when [state] is [LeftToSpendState.ready].
  final Money total;

  /// The period's spending lines, in the Budget screen's order.
  final List<CategoryLine> lines;

  bool get isOver => total.isNegative;

  /// How far over the plan, as a positive amount. Zero when not over.
  Money get overBy => isOver ? -total : Money.zero;
}
