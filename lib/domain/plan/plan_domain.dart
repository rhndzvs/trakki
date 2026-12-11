/// The Stage 1 engine: plans, custom categories and their calculations.
/// Pure Dart, no Flutter imports.
///
/// It lives next to the internship-only engine (`../domain.dart`) until
/// Phase 3b switches the app over and removes the old one. Its names don't
/// clash with the old ones, so the two can be imported together.
library;

export '../budget_status.dart';
export '../month_span.dart' show MonthSpan;
export 'category.dart';
export 'category_changes.dart';
export 'category_draft.dart';
export 'clock.dart';
export 'dashboard_range.dart';
export 'id_generator.dart';
export 'income_mode.dart';
export 'income_mode_change.dart';
export 'month_input_validation.dart';
export 'month_ref.dart';
export 'month_result.dart';
export 'percentages.dart';
export 'plan.dart';
export 'plan_alerts.dart';
export 'plan_calculator.dart';
export 'plan_draft.dart';
export 'plan_entry.dart';
export 'plan_health.dart';
export 'plan_month.dart';
export 'plan_month_view.dart';
export 'plan_months.dart';
export 'plan_selection.dart';
export 'plan_snapshot.dart';
export 'plan_split.dart';
export 'plan_summary.dart';
export 'presets.dart';
export 'sync_record.dart';
