import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/money_text.dart';

/// What an account, or all of them, hold. Below zero gets a warning icon, so
/// it never depends on the minus sign or color alone.
class AccountAmount extends StatelessWidget {
  const AccountAmount(
    this.amount, {
    required this.formatter,
    super.key,
    this.style,
  });

  final Money amount;
  final MoneyFormatter formatter;
  final TextStyle? style;

  static const String belowZeroLabel = 'Below zero';

  @override
  Widget build(BuildContext context) {
    final money = MoneyText(amount, formatter: formatter, style: style);
    if (!amount.isNegative) {
      return money;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          AppIcons.warningOctagon,
          size: AppIconSize.inline,
          color: context.colors.danger,
          semanticLabel: belowZeroLabel,
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(child: money),
      ],
    );
  }
}
