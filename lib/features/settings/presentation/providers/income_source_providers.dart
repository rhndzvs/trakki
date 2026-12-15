import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/currencies.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/income_calculator.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/period_income.dart';

/// Today's period and the money symbol, for the income source sheets.
class IncomeFormData {
  const IncomeFormData({required this.current, required this.currencySymbol});

  /// The period containing today: the latest a new source can start in.
  final BudgetPeriod current;
  final String currencySymbol;
}

/// Null while settings load.
final incomeFormProvider = Provider.autoDispose<IncomeFormData?>((ref) {
  final settings = ref.watch(settingsStreamProvider).value;
  if (settings == null) {
    return null;
  }
  return IncomeFormData(
    current: BudgetPeriod.containing(
      DateOnly.today(ref.watch(clockProvider)),
      settings.periodStartDay,
    ),
    currencySymbol: Currencies.byCode(settings.currencyCode).symbol,
  );
});

/// One source on the Income sources screen.
class IncomeSourceItem {
  const IncomeSourceItem({
    required this.source,
    required this.firstPeriod,
    required this.incomeThisPeriod,
  });

  final IncomeSource source;

  /// The period the source started in.
  final BudgetPeriod firstPeriod;

  /// Its income in today's period, or null when it has no row there.
  final Money? incomeThisPeriod;
}

class IncomeSourceLists {
  const IncomeSourceLists({
    required this.active,
    required this.archived,
    required this.formatter,
  });

  final List<IncomeSourceItem> active;
  final List<IncomeSourceItem> archived;
  final MoneyFormatter formatter;
}

final _allSourcesProvider = StreamProvider.autoDispose<List<IncomeSource>>(
  (ref) => ref.watch(incomeSourceRepositoryProvider).watchAll(),
);

final _periodIncomeProvider = StreamProvider.autoDispose
    .family<List<PeriodIncome>, String>(
      (ref, key) =>
          ref.watch(periodIncomeRepositoryProvider).watchForPeriod(key),
    );

/// Active and archived sources (oldest first), each with its first period
/// and this period's income from `IncomeCalculator`.
final incomeSourceListsProvider =
    Provider.autoDispose<AsyncValue<IncomeSourceLists>>((ref) {
      final settings = ref.watch(settingsStreamProvider);
      final form = ref.watch(incomeFormProvider);
      final sources = ref.watch(_allSourcesProvider);
      final rows = form == null
          ? const AsyncValue<List<PeriodIncome>>.loading()
          : ref.watch(_periodIncomeProvider(form.current.key));
      for (final value in [settings, sources, rows]) {
        if (value case AsyncError(:final error, :final stackTrace)) {
          return AsyncError(error, stackTrace);
        }
      }
      if (form == null || !sources.hasValue || !rows.hasValue) {
        return const AsyncLoading();
      }
      final startDay = settings.requireValue.periodStartDay;
      IncomeSourceItem item(IncomeSource source) {
        final hasRow = rows.requireValue.any(
          (r) => r.incomeSourceId == source.id,
        );
        return IncomeSourceItem(
          source: source,
          firstPeriod: BudgetPeriod.fromKey(source.startsInPeriod, startDay),
          incomeThisPeriod: hasRow
              ? IncomeCalculator.incomeForSource(
                  source,
                  form.current,
                  rows.requireValue,
                )
              : null,
        );
      }

      final all = sources.requireValue;
      return AsyncData(
        IncomeSourceLists(
          active: [
            for (final s in all)
              if (!s.archived) item(s),
          ],
          archived: [
            for (final s in all)
              if (s.archived) item(s),
          ],
          formatter: MoneyFormatter(symbol: form.currencySymbol),
        ),
      );
    });

/// The pay model as the user sees it.
String payModelLabel(PayModel model) => switch (model) {
  PayModel.fixed => 'Fixed amount',
  PayModel.perDay => 'Per day',
};
