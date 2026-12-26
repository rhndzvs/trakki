import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/transfer.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/display/entry_row.dart';
import '../../../../shared/widgets/display/money_text.dart';

/// One transfer on Activity: "GCash to BPI", and the amount with no sign,
/// because the money was neither earned nor spent.
class TransferTile extends StatelessWidget {
  const TransferTile({
    required this.transfer,
    required this.fromName,
    required this.toName,
    required this.formatter,
    super.key,
    this.onTap,
  });

  final Transfer transfer;
  final String fromName;
  final String toName;
  final MoneyFormatter formatter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => EntryRow(
    icon: CategoryIcon.custom(
      icon: AppIcons.arrowsLeftRight,
      color: context.colors.textSecondary,
    ),
    title: '$fromName to $toName',
    // Two names can be long, and the second one matters as much.
    titleMaxLines: 2,
    caption: 'Transfer · ${DateFormatter.day(transfer.occurredOn)}',
    amount: MoneyText(
      transfer.amount,
      formatter: formatter,
      textAlign: TextAlign.end,
    ),
    onTap: onTap,
  );
}
