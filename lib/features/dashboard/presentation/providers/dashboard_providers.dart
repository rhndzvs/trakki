import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/currencies.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/balance.dart';
import '../../../../domain/calculators/balance_change.dart';
import '../../../../domain/calculators/budget_alerts.dart';
import '../../../../domain/calculators/dashboard_aggregator.dart';
import '../../../../domain/calculators/dashboard_range.dart';
import '../../../../domain/calculators/getting_started.dart';
import '../../../../domain/calculators/period_summary_batch.dart';
import '../../../../domain/calculators/week_spending.dart';
import '../../../../domain/models/allocation.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/period_budget.dart';
import '../../../../domain/models/period_income.dart';
import '../../../../domain/models/transaction.dart';
import '../../../shell/presentation/providers/period_providers.dart';

/// Today's period key, or null while the settings load.
final _currentKeyProvider = Provider<String?>((ref) {
  final startDay = ref.watch(
    settingsStreamProvider.select((s) => s.value?.periodStartDay),
  );
  if (startDay == null) {
    return null;
  }
  return BudgetPeriod.containing(ref.watch(todayProvider), startDay).key;
});

/// The range Insights shows. Default This period. Separate from the
/// period Budget and Activity show, and not auto-disposed, so the choice
/// survives tab switches. A custom range is clamped back into bounds when
/// today's period changes (a new month, or a new month start day).
final dashboardRangeProvider =
    NotifierProvider<DashboardRangeNotifier, DashboardRange>(
      DashboardRangeNotifier.new,
    );

class DashboardRangeNotifier extends Notifier<DashboardRange> {
  @override
  DashboardRange build() {
    // Back to This period after a restore.
    ref.watch(dataEpochProvider);
    ref.listen(_currentKeyProvider, (_, currentKey) {
      final range = state;
      if (currentKey != null && range is CustomRange) {
        state = range.clamped(currentKey);
      }
    });
    return const ThisPeriodRange();
  }

  void select(DashboardRange range) {
    final currentKey = ref.read(_currentKeyProvider);
    state = range is CustomRange && currentKey != null
        ? range.clamped(currentKey)
        : range;
  }
}

/// A transaction and its category, archived ones included. The category is
/// null for income.
typedef RecentTransaction = ({Transaction transaction, Category? category});

/// How many transactions Home's "Recent" shows.
const int _recentCount = 3;

/// Everything Home and Insights show. Only [summary] follows [range].
class DashboardView {
  const DashboardView({
    required this.summary,
    required this.currentTotals,
    required this.week,
    required this.balance,
    required this.balanceChange,
    required this.recent,
    required this.alerts,
    required this.gettingStarted,
    required this.formatter,
    required this.range,
    required this.currentPeriod,
  });

  final DashboardSummary summary;

  /// Home's "Where it went". For [currentPeriod] only, like [balance].
  final List<CategoryTotal> currentTotals;

  /// The calendar week around today.
  final WeekSpending week;

  /// For [currentPeriod] only, whatever [range] is.
  final Balance balance;

  /// [balance] against the period before, after as many days. Null when
  /// there is nothing to compare with, or no change.
  final BalanceChange? balanceChange;

  /// Home's "Recent": the latest of [currentPeriod], newest first.
  final List<RecentTransaction> recent;

  /// The Notifications list. For [currentPeriod] only, like [balance].
  final BudgetAlerts alerts;

  /// From every period, whatever [range] is.
  final GettingStarted gettingStarted;
  final MoneyFormatter formatter;
  final DashboardRange range;

  /// Today's period, the latest one any range can reach.
  final BudgetPeriod currentPeriod;
}

/// The periods loaded at once: from the earliest one with data to today's.
typedef _Window = ({String from, String to, int startDay});

final _earliestIncomeKeyProvider = StreamProvider.autoDispose<String?>(
  (ref) => ref.watch(periodIncomeRepositoryProvider).watchEarliestKey(),
);

final _earliestTransactionProvider = StreamProvider.autoDispose<DateTime?>(
  (ref) => ref.watch(transactionRepositoryProvider).watchEarliestDate(),
);

final _allCategoriesProvider = StreamProvider.autoDispose<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);

final _allSourcesProvider = StreamProvider.autoDispose<List<IncomeSource>>(
  (ref) => ref.watch(incomeSourceRepositoryProvider).watchAll(),
);

/// Plans in every period, for the getting-started steps: a plan can sit in a
/// period outside the loaded window (one with no income or transactions).
final _allAllocationsProvider = StreamProvider.autoDispose<List<Allocation>>(
  (ref) => ref.watch(allocationRepositoryProvider).watchAll(),
);

final _allocationsProvider = StreamProvider.autoDispose
    .family<List<Allocation>, _Window>(
      (ref, w) =>
          ref.watch(allocationRepositoryProvider).watchInKeyRange(w.from, w.to),
    );

final _periodIncomeProvider = StreamProvider.autoDispose
    .family<List<PeriodIncome>, _Window>(
      (ref, w) => ref
          .watch(periodIncomeRepositoryProvider)
          .watchInKeyRange(w.from, w.to),
    );

final _periodBudgetsProvider = StreamProvider.autoDispose
    .family<List<PeriodBudget>, _Window>(
      (ref, w) => ref
          .watch(periodBudgetRepositoryProvider)
          .watchInKeyRange(w.from, w.to),
    );

final _transactionsProvider = StreamProvider.autoDispose
    .family<List<Transaction>, _Window>(
      (ref, w) => ref
          .watch(transactionRepositoryProvider)
          .watchInRange(
            BudgetPeriod.fromKey(w.from, w.startDay).start,
            BudgetPeriod.fromKey(w.to, w.startDay).end,
          ),
    );

/// The numbers on Home and Insights, live.
///
/// Waits for today's period to be set up (as Budget does), then loads
/// every period from the earliest one with data to today's in a fixed
/// number of queries, builds one `PeriodSummary` per period
/// (`PeriodSummaryBatch`, the Budget path) and runs `DashboardAggregator`.
/// Past periods are only read, never set up. Changing the range only
/// re-slices the loaded periods; a new window shows loading, never old
/// numbers.
final dashboardSummaryProvider =
    Provider.autoDispose<AsyncValue<DashboardView>>((ref) {
      final settings = ref.watch(settingsStreamProvider);
      final currentKey = ref.watch(_currentKeyProvider);
      if (settings.hasError) {
        return AsyncError(
          settings.error!,
          settings.stackTrace ?? StackTrace.current,
        );
      }
      if (currentKey == null || !settings.hasValue) {
        return const AsyncLoading();
      }
      final startDay = settings.requireValue.periodStartDay;

      final ready = ref.watch(periodSetupProvider(currentKey));
      final earliestIncome = ref.watch(_earliestIncomeKeyProvider);
      final earliestTransaction = ref.watch(_earliestTransactionProvider);
      final first = <AsyncValue<Object?>>[
        ready,
        earliestIncome,
        earliestTransaction,
      ];
      if (first.firstWhereOrNull((a) => a.hasError) case final failed?) {
        return AsyncError(
          failed.error!,
          failed.stackTrace ?? StackTrace.current,
        );
      }
      if (ready.isLoading || first.any((a) => !a.hasValue)) {
        return const AsyncLoading();
      }

      final candidates = [
        ?earliestIncome.requireValue,
        if (earliestTransaction.requireValue case final date?)
          BudgetPeriod.containing(date, startDay).key,
      ]..sort();
      var from = candidates.isEmpty ? currentKey : candidates.first;
      if (from.compareTo(currentKey) > 0) {
        from = currentKey;
      }
      final window = (from: from, to: currentKey, startDay: startDay);

      final categories = ref.watch(_allCategoriesProvider);
      final sources = ref.watch(_allSourcesProvider);
      final allAllocations = ref.watch(_allAllocationsProvider);
      final allocations = ref.watch(_allocationsProvider(window));
      final periodIncome = ref.watch(_periodIncomeProvider(window));
      final periodBudgets = ref.watch(_periodBudgetsProvider(window));
      final transactions = ref.watch(_transactionsProvider(window));
      final inputs = <AsyncValue<Object?>>[
        categories,
        sources,
        allAllocations,
        allocations,
        periodIncome,
        periodBudgets,
        transactions,
      ];
      if (inputs.firstWhereOrNull((a) => a.hasError) case final failed?) {
        return AsyncError(
          failed.error!,
          failed.stackTrace ?? StackTrace.current,
        );
      }
      if (inputs.any((a) => !a.hasValue)) {
        return const AsyncLoading();
      }

      final periods = <BudgetPeriod>[
        for (
          var key = window.from;
          key.compareTo(window.to) <= 0;
          key = BudgetPeriod.nextKey(key)
        )
          BudgetPeriod.fromKey(key, startDay),
      ];
      final today = ref.watch(todayProvider);
      final results = PeriodSummaryBatch.build(
        periods: periods,
        today: today,
        categories: categories.requireValue,
        sources: sources.requireValue,
        allocations: allocations.requireValue,
        periodIncomes: periodIncome.requireValue,
        periodBudgets: periodBudgets.requireValue,
        transactions: transactions.requireValue,
      );
      final range = ref.watch(dashboardRangeProvider);
      final summary = DashboardAggregator.summarize(
        results: results,
        range: range,
        currentKey: currentKey,
      );
      final currency = Currencies.byCode(settings.requireValue.currencyCode);
      return AsyncData(
        DashboardView(
          summary: summary,
          currentTotals: range is ThisPeriodRange
              ? summary.categoryTotals
              : DashboardAggregator.summarize(
                  results: results,
                  range: const ThisPeriodRange(),
                  currentKey: currentKey,
                ).categoryTotals,
          // The window holds every transaction up to today, so also the
          // days of this week that fall in the period before.
          week: WeekSpending.from(
            transactions: transactions.requireValue,
            categories: categories.requireValue,
            today: today,
          ),
          // The window ends at today's period, so the last result is its.
          balance: Balance.from(results.last),
          // The window starts at the earliest data, so when it leaves out
          // the period before, that period has none.
          balanceChange: BalanceChange.from(
            current: results.last,
            today: today,
            categories: categories.requireValue,
            sources: sources.requireValue,
            allocations: allocations.requireValue,
            periodIncomes: periodIncome.requireValue,
            periodBudgets: periodBudgets.requireValue,
            transactions: transactions.requireValue,
          ),
          // The repository gives newest first, the order Activity shows.
          recent: [
            for (final t
                in transactions.requireValue
                    .where((t) => periods.last.contains(t.occurredOn))
                    .take(_recentCount))
              (
                transaction: t,
                category: categories.requireValue.firstWhereOrNull(
                  (c) => c.id == t.categoryId,
                ),
              ),
          ],
          alerts: BudgetAlerts.from(results.last.summary),
          // The window starts at the earliest transaction and none can be
          // later than today, so these are all of them.
          gettingStarted: GettingStarted.from(
            sources: sources.requireValue,
            categories: categories.requireValue,
            allocations: allAllocations.requireValue,
            transactions: transactions.requireValue,
          ),
          formatter: MoneyFormatter(symbol: currency.symbol),
          range: range,
          currentPeriod: periods.last,
        ),
      );
    });

extension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final item in this) {
      if (test(item)) {
        return item;
      }
    }
    return null;
  }
}
