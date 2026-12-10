import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/month_views_provider.dart';
import '../../../domain/domain.dart';
import '../../../data/providers/today_provider.dart';

/// The month the user switched the donut to, as a [monthOrdinal]. Null until
/// they switch, which means "the default month". Kept while the app is open.
class PickedMonthNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void pick(MonthView month) =>
      state = monthOrdinal(month.record.year, month.record.month);
}

final pickedMonthProvider = NotifierProvider<PickedMonthNotifier, int?>(
  PickedMonthNotifier.new,
);

/// The month the donut shows, with its split. Null before setup.
final selectedMonthProvider = Provider<AsyncValue<MonthChoice?>>(
  (ref) => ref
      .watch(monthViewsProvider)
      .whenData(
        (views) => chooseMonth(
          views,
          ref.watch(todayProvider),
          ref.watch(pickedMonthProvider),
        ),
      ),
);
