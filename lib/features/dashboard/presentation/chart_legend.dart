import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// One legend entry: a swatch and its label.
class LegendItem {
  const LegendItem(this.label, this.color, {this.isLine = false});

  final String label;
  final Color color;

  /// Draws a short line instead of a square, for line series.
  final bool isLine;
}

class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.items});

  final List<LegendItem> items;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.sm,
        children: [
          for (final item in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: item.isLine ? 16 : 12,
                  height: item.isLine ? 3 : 12,
                  decoration: BoxDecoration(
                    color: item.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: Text(item.label, style: AppTextStyles.caption)),
              ],
            ),
        ],
      ),
    );
  }
}
