import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/currencies.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/account_balances.dart';
import '../../../../domain/calculators/last_used_account.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/models/transaction.dart';
import '../../../shell/presentation/providers/period_providers.dart';

/// Every account with its amount now. Home's Balance, the Accounts screen,
/// and the transaction sheet all read this one, so they always agree.
class AccountsView {
  const AccountsView({
    required this.balances,
    required this.lastUsedId,
    required this.formatter,
  });

  final AccountBalances balances;

  /// What a new transaction starts with. Null with no active account.
  final String? lastUsedId;
  final MoneyFormatter formatter;
}

final _accountsProvider = StreamProvider.autoDispose<List<Account>>((ref) {
  // The shell keeps these open across tabs, so they read again after a
  // restore.
  ref.watch(dataEpochProvider);
  return ref.watch(accountRepositoryProvider).watchAll();
});

final _correctionsProvider =
    StreamProvider.autoDispose<List<AccountCorrection>>((ref) {
      ref.watch(dataEpochProvider);
      return ref.watch(accountRepositoryProvider).watchCorrections();
    });

/// From every period: an account's amount never starts over.
final _loggedProvider = StreamProvider.autoDispose<List<Transaction>>((ref) {
  ref.watch(dataEpochProvider);
  return ref.watch(transactionRepositoryProvider).watchWithAccount();
});

/// Opens the streams again after an error.
void retryAccounts(WidgetRef ref) {
  ref
    ..invalidate(_accountsProvider)
    ..invalidate(_correctionsProvider)
    ..invalidate(_loggedProvider);
}

final accountsViewProvider = Provider.autoDispose<AsyncValue<AccountsView>>((
  ref,
) {
  final settings = ref.watch(settingsStreamProvider);
  final accounts = ref.watch(_accountsProvider);
  final corrections = ref.watch(_correctionsProvider);
  final logged = ref.watch(_loggedProvider);
  final inputs = <AsyncValue<Object?>>[settings, accounts, corrections, logged];
  for (final input in inputs) {
    if (input.hasError) {
      return AsyncError(input.error!, input.stackTrace ?? StackTrace.current);
    }
  }
  if (inputs.any((input) => !input.hasValue)) {
    return const AsyncLoading();
  }
  final saved = settings.requireValue;
  return AsyncData(
    AccountsView(
      balances: AccountBalances.from(
        accounts: accounts.requireValue,
        corrections: corrections.requireValue,
        transactions: logged.requireValue,
        period: BudgetPeriod.containing(
          ref.watch(todayProvider),
          saved.periodStartDay,
        ),
      ),
      lastUsedId: LastUsedAccount.idFrom(
        accounts: accounts.requireValue,
        logged: logged.requireValue,
      ),
      formatter: MoneyFormatter(
        symbol: Currencies.byCode(saved.currencyCode).symbol,
      ),
    ),
  );
});
