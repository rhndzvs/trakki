import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/payday_schedule.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/paydays.dart';
import '../../../../domain/models/period_income.dart';
import '../../../../domain/models/transaction.dart';
import '../../../accounts/presentation/providers/account_providers.dart';
import '../../../shell/presentation/providers/period_providers.dart';

/// Every source's paydays, with the accounts they can go to. Home's cards,
/// the sheets, and the names of received pay all read this one.
class PaydayView {
  const PaydayView({
    required this.schedule,
    required this.accounts,
    required this.corrections,
    required this.formatter,
  });

  final PaydaySchedule schedule;

  /// Archived ones included, oldest first.
  final List<Account> accounts;
  final List<AccountCorrection> corrections;
  final MoneyFormatter formatter;

  Account? accountById(String? id) {
    for (final a in accounts) {
      if (a.id == id) {
        return a;
      }
    }
    return null;
  }

  /// Active accounts, plus [keep] even if archived since.
  List<Account> accountChoices({String? keep}) => [
    for (final a in accounts)
      if (!a.archived || a.id == keep) a,
  ];

  /// Whether the user may have typed [account]'s amount with pay from
  /// [receivedOn] already in it.
  bool mayAlreadyInclude(Account account, DateTime receivedOn) =>
      PaydaySchedule.mayAlreadyInclude(account, corrections, receivedOn);

  /// The source of received pay, by its name now. Null for anything else.
  String? sourceNameOf(Transaction t) =>
      schedule.sourceById(t.incomeSourceId)?.name;
}

final _sourcesProvider = StreamProvider.autoDispose<List<IncomeSource>>((ref) {
  // The shell keeps these open across tabs, so they read again after a
  // restore.
  ref.watch(dataEpochProvider);
  return ref.watch(incomeSourceRepositoryProvider).watchAll();
});

final _entriesProvider = StreamProvider.autoDispose<List<PeriodIncome>>((ref) {
  ref.watch(dataEpochProvider);
  return ref.watch(periodIncomeRepositoryProvider).watchAll();
});

final _payProvider = StreamProvider.autoDispose<List<Transaction>>((ref) {
  ref.watch(dataEpochProvider);
  return ref.watch(transactionRepositoryProvider).watchPay();
});

final _answersProvider = StreamProvider.autoDispose<List<PaydayAnswer>>((ref) {
  ref.watch(dataEpochProvider);
  return ref.watch(paydayAnswerRepositoryProvider).watchAll();
});

final paydayViewProvider = Provider.autoDispose<AsyncValue<PaydayView>>((ref) {
  final settings = ref.watch(settingsStreamProvider);
  final accounts = ref.watch(accountsViewProvider);
  final sources = ref.watch(_sourcesProvider);
  final entries = ref.watch(_entriesProvider);
  final pay = ref.watch(_payProvider);
  final answers = ref.watch(_answersProvider);
  final inputs = <AsyncValue<Object?>>[
    settings,
    accounts,
    sources,
    entries,
    pay,
    answers,
  ];
  for (final input in inputs) {
    if (input.hasError) {
      return AsyncError(input.error!, input.stackTrace ?? StackTrace.current);
    }
  }
  if (inputs.any((input) => !input.hasValue)) {
    return const AsyncLoading();
  }
  final view = accounts.requireValue;
  return AsyncData(
    PaydayView(
      schedule: PaydaySchedule(
        sources: sources.requireValue,
        entries: entries.requireValue,
        pay: pay.requireValue,
        answers: answers.requireValue,
        startDay: settings.requireValue.periodStartDay,
        today: ref.watch(todayProvider),
      ),
      accounts: [for (final b in view.balances.all) b.account],
      corrections: view.corrections,
      formatter: view.formatter,
    ),
  );
});
