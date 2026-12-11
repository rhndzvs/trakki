import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/amount_text.dart';

/// A labelled total: small muted label, large figure, colored icon.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.centavos,
    required this.icon,
    required this.color,
  });

  final String label;
  final int centavos;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final value = Formatters.currency(centavos);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(label, style: AppTextStyles.label)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              // Long totals show in compact form in half-width cards.
              AmountText(centavos, style: AppTextStyles.kpiValue),
            ],
          ),
        ),
      ),
    );
  }
}
