import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/month_views_provider.dart';
import '../../../domain/month_view.dart';

/// One month's view by id; null when the month does not exist.
final monthViewProvider = Provider.family<AsyncValue<MonthView?>, int>((
  ref,
  monthId,
) {
  return ref
      .watch(monthViewsProvider)
      .whenData(
        (views) => views.where((v) => v.record.id == monthId).firstOrNull,
      );
});
