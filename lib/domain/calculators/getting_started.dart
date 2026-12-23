import '../models/allocation.dart';
import '../models/category.dart';
import '../models/income_source.dart';
import '../models/transaction.dart';

/// The first things a new user does, in order.
enum GettingStartedStep { addIncome, planBudget, logExpense }

/// Which getting-started steps are done. Always worked out from the saved
/// data, never stored.
class GettingStarted {
  const GettingStarted({required this.done, required this.hasActiveCategory});

  /// Pass live (not deleted) rows from every period, not just the current
  /// one: a new month must never undo a step. Archived sources and
  /// categories count, so archiving never undoes a step either.
  factory GettingStarted.from({
    required List<IncomeSource> sources,
    required List<Category> categories,
    required List<Allocation> allocations,
    required List<Transaction> transactions,
  }) {
    bool logged(TransactionType type) =>
        transactions.any((t) => t.type == type);

    // A percent counts even while income is zero: with no income yet, a
    // percent is the only plan that is not over budget. A value of zero is
    // not a plan (saving only a unit rate creates a fixed zero).
    final categoryIds = {for (final c in categories) c.id};
    final planned = allocations.any(
      (a) => a.value > 0 && categoryIds.contains(a.categoryId),
    );

    return GettingStarted(
      done: {
        // One-off income counts, for users with no regular source.
        if (sources.isNotEmpty || logged(TransactionType.income))
          GettingStartedStep.addIncome,
        if (planned) GettingStartedStep.planBudget,
        // Savings deposits are logged as expenses, so they count too.
        if (logged(TransactionType.expense)) GettingStartedStep.logExpense,
      },
      hasActiveCategory: categories.any((c) => !c.archived),
    );
  }

  final Set<GettingStartedStep> done;

  /// False when there is nothing to plan for yet, so planning starts with
  /// adding (or restoring) a category.
  final bool hasActiveCategory;

  bool isDone(GettingStartedStep step) => done.contains(step);

  bool get allDone => done.length == GettingStartedStep.values.length;
}
