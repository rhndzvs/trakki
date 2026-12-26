import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/currencies.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/activity_calculator.dart';
import '../../../../domain/calculators/period_categories.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/category_order.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/transaction.dart';
import '../../../accounts/presentation/providers/account_providers.dart';
import '../../../income/presentation/providers/payday_providers.dart';
import '../../../shell/presentation/providers/period_providers.dart';

/// Every category, archived ones included, so old transactions can still
/// show their category's name and icon.
///
/// `AppShell` watches this for as long as the tabs are open, so the
/// transaction sheet has its categories in its first frame and never opens
/// half ready. Only this live list is kept, not [transactionFormProvider]:
/// that one works out "today" each time a sheet opens.
final allCategoriesProvider = StreamProvider.autoDispose<List<Category>>((ref) {
  // Kept across tabs, so it reads again after a restore.
  ref.watch(dataEpochProvider);
  return ref.watch(categoryRepositoryProvider).watchAll();
});

/// Categories sorted by `sortOrder` (then name and id, [compareCategories]).
/// Never relies on repository order.
List<Category> _sorted(Iterable<Category> categories) =>
    [...categories]..sort(compareCategories);

/// Categories an expense can be logged in: the active ones.
List<Category> loggableCategories(List<Category> all) =>
    _sorted(all.where((c) => !c.archived));

/// What the add and edit sheet needs: the money format, every category and
/// account, and today's date limits.
class TransactionFormData {
  const TransactionFormData({
    required this.formatter,
    required this.categories,
    required this.accounts,
    required this.lastUsedAccountId,
    required this.paySources,
    required this.today,
    required this.earliest,
  });

  final MoneyFormatter formatter;

  /// All categories, archived included, in sort order.
  final List<Category> categories;

  /// All accounts, archived included, oldest first.
  final List<Account> accounts;

  /// What a new transaction starts with. Null with no active account.
  final String? lastUsedAccountId;

  /// The sources income can be pay from (`PaydaySchedule.payable`).
  final List<IncomeSource> paySources;

  /// The latest date allowed: no transactions in the future.
  final DateTime today;

  /// The earliest date offered: the start of the oldest period the app
  /// lets the user open.
  final DateTime earliest;

  String get currencySymbol => formatter.symbol;

  Category? categoryById(String? id) {
    for (final c in categories) {
      if (c.id == id) {
        return c;
      }
    }
    return null;
  }

  /// The chips to offer: loggable categories, plus [keep] (the category an
  /// edited transaction already has) even if archived since.
  List<Category> choices({String? keep}) {
    final usable = loggableCategories(categories);
    final kept = categoryById(keep);
    if (kept == null || usable.contains(kept)) {
      return usable;
    }
    return _sorted([...usable, kept]);
  }

  Account? accountById(String? id) {
    for (final a in accounts) {
      if (a.id == id) {
        return a;
      }
    }
    return null;
  }

  /// The accounts to offer: active ones, plus [keep] (the account an edited
  /// transaction already has) even if archived since.
  List<Account> accountChoices({String? keep}) => [
    for (final a in accounts)
      if (!a.archived || a.id == keep) a,
  ];
}

final transactionFormProvider =
    Provider.autoDispose<AsyncValue<TransactionFormData>>((ref) {
      final settings = ref.watch(settingsStreamProvider);
      final categories = ref.watch(allCategoriesProvider);
      final accounts = ref.watch(accountsViewProvider);
      final paydays = ref.watch(paydayViewProvider);
      final inputs = <AsyncValue<Object?>>[
        settings,
        categories,
        accounts,
        paydays,
      ];
      for (final input in inputs) {
        if (input.hasError) {
          return AsyncError(
            input.error!,
            input.stackTrace ?? StackTrace.current,
          );
        }
      }
      if (inputs.any((input) => !input.hasValue)) {
        return const AsyncLoading();
      }
      // Never null here: the settings are loaded.
      final (:today, :earliest) = ref.watch(logDatesProvider)!;
      return AsyncData(
        TransactionFormData(
          formatter: MoneyFormatter(
            symbol: Currencies.byCode(settings.requireValue.currencyCode)
                .symbol,
          ),
          categories: _sorted(categories.requireValue),
          accounts: [
            for (final b in accounts.requireValue.balances.all) b.account,
          ],
          lastUsedAccountId: accounts.requireValue.lastUsedId,
          paySources: paydays.requireValue.schedule.payable,
          today: today,
          earliest: earliest,
        ),
      );
    });

/// The Activity filter. Resets to "All" whenever the viewed period changes.
final activityFilterProvider =
    NotifierProvider.autoDispose<ActivityFilterNotifier, ActivityFilter>(
      ActivityFilterNotifier.new,
    );

class ActivityFilterNotifier extends Notifier<ActivityFilter> {
  @override
  ActivityFilter build() {
    // Watching the key rebuilds this, back to "All", when it changes.
    ref.watch(selectedPeriodProvider.select((s) => s.period.key));
    // A restore can remove the filtered category, even in the same period.
    ref.watch(dataEpochProvider);
    return const AllActivity();
  }

  void select(ActivityFilter filter) => state = filter;
}

/// Everything the Activity screen shows for the viewed period.
class ActivityView {
  const ActivityView({
    required this.period,
    required this.isCurrentPeriod,
    required this.summary,
    required this.filter,
    required this.filterCategories,
    required this.categories,
    required this.accounts,
    required this.paydays,
    required this.formatter,
  });

  /// Names the source of each received pay.
  final PaydayView paydays;

  final BudgetPeriod period;

  /// False for a past period (later ones can't be opened).
  final bool isCurrentPeriod;
  final ActivitySummary summary;
  final ActivityFilter filter;

  /// One filter chip each, in sort order.
  final List<Category> filterCategories;

  /// Every category, archived included, to show each transaction's.
  final List<Category> categories;

  /// Every account, archived included, to name each transfer's.
  final List<Account> accounts;
  final MoneyFormatter formatter;

  /// Looked up each time, so a renamed account shows its new name.
  String accountName(String id) => accounts.firstWhere((a) => a.id == id).name;

  Category? categoryOf(Transaction t) {
    for (final c in categories) {
      if (c.id == t.categoryId) {
        return c;
      }
    }
    return null;
  }
}

final _periodTransactionsProvider = StreamProvider.autoDispose
    .family<List<Transaction>, BudgetPeriod>(
      (ref, period) =>
          ref.watch(transactionRepositoryProvider).watchInPeriod(period),
    );

final activityViewProvider = Provider.autoDispose<AsyncValue<ActivityView>>((
  ref,
) {
  final selected = ref.watch(selectedPeriodProvider);
  final period = selected.period;

  // Screens that show a period set it up first (AGENTS.md screen rules).
  final ready = ref.watch(periodSetupProvider(period.key));
  if (ready.hasError) {
    return AsyncError(ready.error!, ready.stackTrace ?? StackTrace.current);
  }
  if (!ready.hasValue || ready.isLoading) {
    return const AsyncLoading();
  }

  final settings = ref.watch(settingsStreamProvider);
  final categories = ref.watch(allCategoriesProvider);
  final transactions = ref.watch(_periodTransactionsProvider(period));
  final accounts = ref.watch(accountsViewProvider);
  final paydays = ref.watch(paydayViewProvider);
  final filter = ref.watch(activityFilterProvider);
  final inputs = <AsyncValue<Object?>>[
    paydays,
    settings,
    categories,
    transactions,
    accounts,
  ];
  for (final input in inputs) {
    if (input.hasError) {
      return AsyncError(input.error!, input.stackTrace ?? StackTrace.current);
    }
  }
  if (inputs.any((input) => !input.hasValue)) {
    return const AsyncLoading();
  }

  final all = categories.requireValue;
  return AsyncData(
    ActivityView(
      period: period,
      isCurrentPeriod: selected.isCurrent,
      filter: filter,
      summary: ActivityCalculator.summarize(
        transactions: transactions.requireValue,
        transfers: [
          for (final t in accounts.requireValue.transfers)
            if (period.contains(t.occurredOn)) t,
        ],
        categories: all,
        filter: filter,
      ),
      // Archived categories with transactions this period stay filterable.
      filterCategories: PeriodCategories.forActivityFilter(
        all: all,
        transactions: transactions.requireValue,
      ),
      categories: all,
      accounts: [for (final b in accounts.requireValue.balances.all) b.account],
      paydays: paydays.requireValue,
      formatter: MoneyFormatter(
        symbol: Currencies.byCode(settings.requireValue.currencyCode).symbol,
      ),
    ),
  );
});
