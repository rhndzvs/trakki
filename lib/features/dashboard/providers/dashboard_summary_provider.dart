import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/month_views_provider.dart';
import '../../../domain/dashboard_summary.dart';

/// Internship totals and chart series. Updates whenever settings, month
/// inputs or entries change.
final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummary>>(
  (ref) => ref.watch(monthViewsProvider).whenData(summarizeMonths),
);
