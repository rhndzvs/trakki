import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/app_list_tile.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/income_source_providers.dart';
import '../widgets/income_source_sheet.dart';

/// Every income source: active ones first, then the archived ones in a
/// collapsed section with Restore.
class IncomeSourcesScreen extends ConsumerWidget {
  const IncomeSourcesScreen({super.key});

  static const String emptyMessage =
      'No income sources yet. Add one to start budgeting.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(incomeSourceListsProvider);
    return AppScaffold(
      title: 'Income sources',
      leading: AppIconButton(
        icon: AppIcons.arrowLeft,
        semanticLabel: 'Back',
        onPressed: () => context.pop(),
      ),
      body: switch (lists) {
        AsyncValue(:final value?) => _IncomeSourcesBody(lists: value),
        AsyncValue(hasError: true) => EmptyState(
          icon: AppIcons.warning,
          message: "We couldn't load your income sources. Please try again.",
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(incomeSourceListsProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _IncomeSourcesBody extends ConsumerStatefulWidget {
  const _IncomeSourcesBody({required this.lists});

  final IncomeSourceLists lists;

  @override
  ConsumerState<_IncomeSourcesBody> createState() => _IncomeSourcesBodyState();
}

class _IncomeSourcesBodyState extends ConsumerState<_IncomeSourcesBody> {
  bool _showArchived = false;

  Future<void> _restore(IncomeSourceItem item) async {
    try {
      await ref.read(incomeActionsProvider).restore(item.source.id);
      if (mounted) {
        AppSnackbar.show(context, '${item.source.name} restored');
      }
    } on Object catch (error) {
      debugPrint('Restoring failed: $error');
      if (mounted) {
        AppSnackbar.show(context, "Couldn't restore it. Please try again.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lists = widget.lists;
    if (lists.active.isEmpty && lists.archived.isEmpty) {
      return EmptyState(
        icon: AppIcons.coins,
        message: IncomeSourcesScreen.emptyMessage,
        actionLabel: 'Add income source',
        onAction: () => IncomeSourceSheet.open(context),
      );
    }
    return ListView(
      padding: EdgeInsets.only(
        bottom:
            AppSpacing.sectionGap + AppScaffold.contentBottomPadding(context),
      ),
      children: [
        AppButton(
          label: 'Add income source',
          icon: AppIcons.plus,
          variant: AppButtonVariant.tonal,
          expand: true,
          onPressed: () => IncomeSourceSheet.open(context),
        ),
        const SizedBox(height: AppSpacing.md),
        if (lists.active.isEmpty)
          const EmptyState(
            icon: AppIcons.coins,
            message: IncomeSourcesScreen.emptyMessage,
          ),
        for (final item in lists.active)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              onTap: () =>
                  IncomeSourceSheet.open(context, existing: item.source),
              semanticLabel: item.source.name,
              child: _SourceTile(item: item, formatter: lists.formatter),
            ),
          ),
        if (lists.archived.isNotEmpty) _archivedSection(lists.archived),
      ],
    );
  }

  Widget _archivedSection(List<IncomeSourceItem> archived) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: AppCard(
        child: Column(
          children: [
            AppListTile(
              leading: const AppIcon(AppIcons.archive),
              title: 'Archived',
              subtitle: '${archived.length} archived',
              trailing: AppIcon(
                _showArchived ? AppIcons.caretUp : AppIcons.caretDown,
                size: AppIconSize.inline,
                color: context.colors.textSecondary,
              ),
              onTap: () => setState(() => _showArchived = !_showArchived),
            ),
            if (_showArchived)
              for (final item in archived)
                AppListTile(
                  leading: _incomeIcon(context),
                  title: item.source.name,
                  subtitle: payModelLabel(item.source.payModel),
                  trailing: AppButton(
                    label: 'Restore',
                    icon: AppIcons.arrowCounterClockwise,
                    variant: AppButtonVariant.text,
                    onPressed: () => _restore(item),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

Widget _incomeIcon(BuildContext context) =>
    CategoryIcon.custom(icon: AppIcons.coins, color: context.colors.accent);

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.item, required this.formatter});

  final IncomeSourceItem item;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final income = item.incomeThisPeriod;
    return LayoutBuilder(
      builder: (context, constraints) => AppListTile(
        leading: _incomeIcon(context),
        title: item.source.name,
        subtitle:
            '${payModelLabel(item.source.payModel)} · Since '
            '${DateFormatter.day(item.firstPeriod.start)}',
        // The amount never takes more than half the row (DESIGN.md 4).
        trailing: income == null
            ? null
            : ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
                child: MoneyText(income, formatter: formatter),
              ),
      ),
    );
  }
}
