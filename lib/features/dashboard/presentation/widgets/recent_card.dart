import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/models/transaction.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/display/transaction_tile.dart';
import '../../../shell/presentation/app_tab.dart';
import '../../../shell/presentation/providers/period_providers.dart';
import '../../../transactions/presentation/widgets/transaction_sheet.dart';
import '../providers/dashboard_providers.dart';

/// The latest transactions of today's period (PRD 6.8). A row opens the
/// edit sheet, and "See all" opens Activity.
class RecentCard extends ConsumerWidget {
  const RecentCard({
    required this.recent,
    required this.formatter,
    required this.sourceNameOf,
    super.key,
  });

  /// The income source of received pay, null for anything else.
  final String? Function(Transaction) sourceNameOf;

  /// Not empty. Shown in this order.
  final List<RecentTransaction> recent;
  final MoneyFormatter formatter;

  static const String title = 'Recent';
  static const String seeAllLabel = 'See all';

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeader(
          title: title,
          actionLabel: seeAllLabel,
          onAction: () {
            // Activity may have been left on an older period.
            ref.read(selectedPeriodProvider.notifier).backToCurrent();
            // Pushed on top of Home, so Back returns here.
            context.push(AppTab.activity.path);
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final (:transaction, :category) in recent)
          TransactionTile(
            transaction: transaction,
            category: category,
            sourceName: sourceNameOf(transaction),
            formatter: formatter,
            onTap: () => TransactionSheet.open(context, existing: transaction),
          ),
      ],
    ),
  );
}
