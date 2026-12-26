import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/activity_calculator.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../../../../shared/widgets/display/transaction_tile.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../../../accounts/presentation/widgets/transfer_sheet.dart';
import '../providers/transaction_providers.dart';
import 'transaction_sheet.dart';
import 'transfer_tile.dart';

/// The totals for what is shown, then the entries under one header per day,
/// newest day first. Every number comes from the view's `ActivitySummary`.
class ActivityList extends StatelessWidget {
  const ActivityList({required this.view, super.key});

  final ActivityView view;

  @override
  Widget build(BuildContext context) {
    final summary = view.summary;
    return ListView(
      // Room for the Add button, so it never covers the last transaction.
      padding: EdgeInsets.only(
        bottom: AppScaffold.contentBottomPadding(context),
      ),
      children: [
        // Transfers are in none of the totals, so they would all be zero.
        if (view.filter is! TransfersActivity) _Totals(view: view),
        for (final (i, day) in summary.days.indexed) ...[
          if (i > 0 || view.filter is! TransfersActivity)
            const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(
              DateFormatter.day(day.date),
              style: context.textStyles.label,
            ),
          ),
          for (final entry in day.entries)
            switch (entry) {
              TransactionEntry(transaction: final t) => TransactionTile(
                transaction: t,
                category: view.categoryOf(t),
                sourceName: view.paydays.sourceNameOf(t),
                formatter: view.formatter,
                onTap: () => TransactionSheet.open(context, existing: t),
              ),
              TransferEntry(transfer: final t) => TransferTile(
                transfer: t,
                fromName: view.accountName(t.fromAccountId),
                toName: view.accountName(t.toAccountId),
                formatter: view.formatter,
                onTap: () => TransferSheet.open(context, existing: t),
              ),
            },
        ],
      ],
    );
  }
}

/// "Spent ₱X · Income ₱Y", plus "Saved ₱Z" when there were deposits:
/// saving is not spending, so it is never added to Spent.
class _Totals extends StatelessWidget {
  const _Totals({required this.view});

  final ActivityView view;

  @override
  Widget build(BuildContext context) {
    final summary = view.summary;
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        _Total(label: 'Spent', amount: summary.spent, view: view),
        if (summary.saved.isPositive)
          _Total(label: 'Saved', amount: summary.saved, view: view),
        _Total(label: 'Income', amount: summary.income, view: view),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.amount, required this.view});

  final String label;
  final Money amount;
  final ActivityView view;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(label, style: context.textStyles.bodySmall),
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: MoneyText(amount, formatter: view.formatter)),
        ],
      ),
    );
  }
}
