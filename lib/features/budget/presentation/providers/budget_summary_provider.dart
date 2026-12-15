import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/currencies.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/period_summary.dart';
import '../../../../domain/calculators/period_summary_calculator.dart';
import '../../../../domain/models/allocation.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/period_budget.dart';
import '../../../../domain/models/period_income.dart';
import '../../../../domain/models/transaction.dart';
import '../../../../domain/usecases/prepare_period.dart';
import 'selected_period_provider.dart';

/// Everything the Budget screen shows for one period.
class BudgetView {
  const BudgetView({
    required this.period,
    required this.summary,
    required this.formatter,
    required this.allocations,
    required this.periodBudget,
  });

  final BudgetPeriod period;
  final PeriodSummary summary;

  /// Formats money in the user's currency.
  final MoneyFormatter formatter;

  /// The period's raw plan, for checking a proposed change with
  /// `PlanChecker`. Every number shown still comes from [summary].
  final List<Allocation> allocations;

  /// Holds the "add leftover to savings" switch for this period.
  final PeriodBudget periodBudget;

  String get currencySymbol => formatter.symbol;

  /// Whether any active category is a savings category, so leftover money
  /// has somewhere to go.
  bool get hasSavingsCategory =>
      summary.lines.any((l) => l.category.kind == CategoryKind.savings);
}

/// Gets the period ready once each time it is selected: income rows, and a
/// copy of the nearest plan if it has none (`PreparePeriod`). Watched by
/// [budgetSummaryProvider], never called from a widget's build.
final periodSetupProvider = FutureProvider.autoDispose
    .family<PreparedPeriod, String>(
      (ref, periodKey) => ref.read(preparePeriodProvider)(periodKey),
    );

final _activeCategoriesProvider = StreamProvider.autoDispose<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchActive(),
);

/// All sources, archived ones included, so a past period keeps counting
/// a source that was archived later.
final _allSourcesProvider = StreamProvider.autoDispose<List<IncomeSource>>(
  (ref) => ref.watch(incomeSourceRepositoryProvider).watchAll(),
);

final _allocationsProvider = StreamProvider.autoDispose
    .family<List<Allocation>, String>(
      (ref, periodKey) =>
          ref.watch(allocationRepositoryProvider).watchForPeriod(periodKey),
    );

final _periodIncomeProvider = StreamProvider.autoDispose
    .family<List<PeriodIncome>, String>(
      (ref, periodKey) =>
          ref.watch(periodIncomeRepositoryProvider).watchForPeriod(periodKey),
    );

/// Creates the period's budget row (with defaults) if it is missing.
final _periodBudgetProvider = StreamProvider.autoDispose
    .family<PeriodBudget, String>(
      (ref, periodKey) =>
          ref.watch(periodBudgetRepositoryProvider).watch(periodKey),
    );

final _transactionsProvider = StreamProvider.autoDispose
    .family<List<Transaction>, BudgetPeriod>(
      (ref, period) =>
          ref.watch(transactionRepositoryProvider).watchInPeriod(period),
    );

/// The selected period's numbers, live. Every input is a database stream,
/// so any write updates the screen.
///
/// Loading until the period's income rows exist: the period-income stream
/// is only started after `ensurePeriod` has finished, so the screen never
/// shows a "zero income" frame. Inputs are keyed by period, so switching
/// periods shows loading, never the previous period's numbers.
final budgetSummaryProvider = Provider.autoDispose<AsyncValue<BudgetView>>((
  ref,
) {
  final period = ref.watch(selectedPeriodProvider).period;

  // The period-income and allocation streams start only after setup, so
  // their first query already sees the new rows and the copied plan.
  final ready = ref.watch(periodSetupProvider(period.key));
  if (ready.hasError) {
    return AsyncError(ready.error!, ready.stackTrace ?? StackTrace.current);
  }
  if (!ready.hasValue || ready.isLoading) {
    return const AsyncLoading();
  }

  final settings = ref.watch(settingsStreamProvider);
  final categories = ref.watch(_activeCategoriesProvider);
  final sources = ref.watch(_allSourcesProvider);
  final allocations = ref.watch(_allocationsProvider(period.key));
  final periodIncome = ref.watch(_periodIncomeProvider(period.key));
  final periodBudget = ref.watch(_periodBudgetProvider(period.key));
  final transactions = ref.watch(_transactionsProvider(period));

  final inputs = <AsyncValue<Object?>>[
    settings,
    categories,
    sources,
    allocations,
    periodIncome,
    periodBudget,
    transactions,
  ];
  for (final input in inputs) {
    if (input.hasError) {
      return AsyncError(input.error!, input.stackTrace ?? StackTrace.current);
    }
  }
  if (inputs.any((input) => !input.hasValue)) {
    return const AsyncLoading();
  }

  final currency = Currencies.byCode(settings.requireValue.currencyCode);
  return AsyncData(
    BudgetView(
      period: period,
      formatter: MoneyFormatter(symbol: currency.symbol),
      allocations: allocations.requireValue,
      periodBudget: periodBudget.requireValue,
      summary: PeriodSummaryCalculator.calculate(
        period: period,
        today: DateOnly.today(ref.watch(clockProvider)),
        categories: categories.requireValue,
        allocations: allocations.requireValue,
        sources: sources.requireValue,
        periodIncomes: periodIncome.requireValue,
        periodBudget: periodBudget.requireValue,
        transactions: transactions.requireValue,
      ),
    ),
  );
});
