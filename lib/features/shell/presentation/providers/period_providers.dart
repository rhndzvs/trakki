import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleListener;

import '../../../../core/utils/date_only.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/usecases/prepare_period.dart';

// The period shared by every tab that shows one (Budget and Activity), so
// they always show the same period.

/// The phone's local day. Read again each time the app comes back to the
/// foreground, because it can stay open overnight.
final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
);

class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    final lifecycle = AppLifecycleListener(
      onResume: () => state = DateOnly.today(clock),
    );
    ref.onDispose(lifecycle.dispose);
    return DateOnly.today(clock);
  }
}

/// Gets a period ready once each time it is selected: income rows, and a
/// copy of the nearest plan if it has none (`PreparePeriod`). Watched by
/// the screens' data providers, never called from a widget's build logic.
final periodSetupProvider = FutureProvider.autoDispose
    .family<PreparedPeriod, String>((ref, periodKey) {
      // A restore replaces the data, so today's period is set up again, and
      // only that one. Home stays loaded behind Settings and can still hold
      // the period of the old start day: setting that up would write a plan
      // the backup does not have.
      ref.listen(dataEpochProvider, (_, _) async {
        // Not from the settings stream, which can still have the old day.
        final settings = await ref.read(settingsRepositoryProvider).get();
        if (!ref.mounted) return;
        final current = BudgetPeriod.containing(
          ref.read(todayProvider),
          settings.periodStartDay,
        );
        if (periodKey == current.key) ref.invalidateSelf();
      });
      return ref.read(preparePeriodProvider)(periodKey);
    });

/// The period being viewed, and how far it is from today's period.
class SelectedPeriod {
  const SelectedPeriod({
    required this.period,
    required this.current,
    required this.offset,
  });

  /// How far back the user may go from today's period. They can never go
  /// past it: a future period would be set up with today's plan and rates
  /// and then keep them, even after the user changes those later.
  static const int maxBack = BudgetPeriod.maxPeriodsBack;

  final BudgetPeriod period;

  /// The period containing today.
  final BudgetPeriod current;

  /// Periods from [current]: negative is the past.
  final int offset;

  bool get isCurrent => offset == 0;
  bool get canGoBack => offset > -maxBack;
  bool get canGoForward => offset < 0;
}

/// Starts on the period containing today (the phone's local day). Not
/// auto-disposed, so the choice survives switching tabs. Rebuilds, and so
/// goes back to today's period, if the start day changes, a new period
/// begins, or a backup is restored.
///
/// Only used inside the shell, where the router has already loaded the
/// settings.
final selectedPeriodProvider =
    NotifierProvider<SelectedPeriodNotifier, SelectedPeriod>(
      SelectedPeriodNotifier.new,
    );

class SelectedPeriodNotifier extends Notifier<SelectedPeriod> {
  @override
  SelectedPeriod build() {
    // Back to today's period after a restore, too.
    ref.watch(dataEpochProvider);
    final startDay = ref.watch(
      settingsStreamProvider.select((s) => s.requireValue.periodStartDay),
    );
    // Only the key: a new day in the same period keeps the user's choice.
    final currentKey = ref.watch(
      todayProvider.select((t) => BudgetPeriod.containing(t, startDay).key),
    );
    final current = BudgetPeriod.fromKey(currentKey, startDay);
    return SelectedPeriod(period: current, current: current, offset: 0);
  }

  void previous() {
    if (state.canGoBack) {
      _moveTo(state.offset - 1, state.period.previous());
    }
  }

  void next() {
    if (state.canGoForward) {
      _moveTo(state.offset + 1, state.period.next());
    }
  }

  void backToCurrent() => _moveTo(0, state.current);

  void _moveTo(int offset, BudgetPeriod period) {
    state = SelectedPeriod(
      period: period,
      current: state.current,
      offset: offset,
    );
  }
}

/// The days something can be logged on.
typedef LogDates = ({DateTime today, DateTime earliest});

/// From the start of the oldest period the app lets the user open, up to
/// today. Null while the settings load. Auto-disposed, so "today" is worked
/// out again each time a sheet opens.
final logDatesProvider = Provider.autoDispose<LogDates?>((ref) {
  final startDay = ref.watch(
    settingsStreamProvider.select((s) => s.value?.periodStartDay),
  );
  if (startDay == null) {
    return null;
  }
  final today = DateOnly.today(ref.watch(clockProvider));
  var earliest = BudgetPeriod.containing(today, startDay);
  for (var i = 0; i < SelectedPeriod.maxBack; i++) {
    earliest = earliest.previous();
  }
  return (today: today, earliest: earliest.start);
});
