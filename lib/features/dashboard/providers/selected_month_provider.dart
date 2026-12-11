import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/plan_month_views_provider.dart';
import '../../../data/providers/today_provider.dart';
import '../../../domain/plan/plan_domain.dart';

/// The month the user switched the donut to. Null until they switch, which
/// means "the default month". Kept while the app is open.
class PickedMonthNotifier extends Notifier<MonthRef?> {
  @override
  MonthRef? build() => null;

  void pick(PlanMonthView month) => state = month.ref;
}

final pickedMonthProvider = NotifierProvider<PickedMonthNotifier, MonthRef?>(
  PickedMonthNotifier.new,
);

/// The month the donut shows, with its split. Null before setup.
final selectedMonthProvider = Provider<AsyncValue<PlanMonthChoice?>>(
  (ref) => ref
      .watch(planMonthViewsProvider)
      .whenData(
        (views) => choosePlanMonth(
          views,
          ref.watch(todayProvider),
          ref.watch(pickedMonthProvider),
        ),
      ),
);
