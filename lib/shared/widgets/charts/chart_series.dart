import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';

/// One named line or set of bars. [values] holds one amount per x label.
/// Money stays Money here; it becomes a plot position only inside
/// `chart_style.dart`.
class ChartSeries {
  const ChartSeries({
    required this.name,
    required this.color,
    required this.values,
    this.dashed = false,
  });

  final String name;
  final Color color;
  final List<Money> values;

  /// Line charts only: draw the line dashed (for a target).
  final bool dashed;
}
