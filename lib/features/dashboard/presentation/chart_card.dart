import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import 'chart_legend.dart';
import 'chart_parts.dart';

/// A titled chart with its legend, or a friendly message when there is
/// nothing to show yet. The chart is read out as [semanticLabel].
class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.legend,
    required this.hasData,
    required this.emptyMessage,
    required this.semanticLabel,
    required this.chart,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  final String title;
  final List<LegendItem> legend;
  final bool hasData;
  final String emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  /// Built only when [hasData] is true.
  final String Function() semanticLabel;
  final Widget Function() chart;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: AppTextStyles.sectionTitle),
            ),
            const SizedBox(height: AppSpacing.md),
            if (hasData) ...[
              ChartLegend(items: legend),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                label: semanticLabel(),
                excludeSemantics: true,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: ChartParts.maxTextScale,
                  child: SizedBox(height: 220, child: chart()),
                ),
              ),
            ] else
              _Empty(
                message: emptyMessage,
                actionLabel: emptyActionLabel,
                onAction: onEmptyAction,
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.calculatedTint,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.bar_chart_rounded,
            size: AppSpacing.xxxl,
            color: AppColors.mutedText,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(message, style: AppTextStyles.body, textAlign: TextAlign.center),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
