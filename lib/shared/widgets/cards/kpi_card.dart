import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../display/money_text.dart';
import 'app_card.dart';

/// One large amount under a small grey label (DESIGN.md section 8). Built
/// on [AppCard].
///
/// The label wraps to two lines, then ends with an ellipsis; the amount is
/// one line through [MoneyText], so large amounts and large text never
/// break the layout.
class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.label,
    required this.value,
    required this.formatter,
    super.key,
    this.valueColor,
  });

  final String label;
  final Money value;
  final MoneyFormatter formatter;

  /// Null is the normal text color.
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: context.textStyles.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xs),
        MoneyText(
          value,
          formatter: formatter,
          style: context.textStyles.headline,
          color: valueColor,
        ),
      ],
    ),
  );
}
