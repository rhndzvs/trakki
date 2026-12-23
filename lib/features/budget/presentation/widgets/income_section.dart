import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/period_summary.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/validators/input_validators.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/inputs/count_field.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../providers/budget_summary_provider.dart';

/// This period's income: one block per source, plus one-off income.
class IncomeSection extends StatelessWidget {
  const IncomeSection({required this.view, super.key});

  final BudgetView view;

  @override
  Widget build(BuildContext context) {
    final summary = view.summary;
    final hasSources = summary.incomeLines.isNotEmpty;
    final hasOneOff = summary.oneOffIncome.isPositive;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SectionHeader(title: 'Income'),
        const SizedBox(height: AppSpacing.md),
        if (!hasSources && !hasOneOff) _NoIncome(isPast: !view.isCurrentPeriod),
        if (hasSources)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, line) in summary.incomeLines.indexed) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.sectionGap),
                  _IncomeBlock(
                    // Fresh fields for every period and source.
                    key: ValueKey('${view.period.key}/${line.source.id}'),
                    line: line,
                    view: view,
                  ),
                ],
              ],
            ),
          ),
        if (hasOneOff) ...[
          if (hasSources) const SizedBox(height: AppSpacing.cardGap),
          CalculatedField(
            label: 'One-off income',
            value: summary.oneOffIncome,
            formatter: view.formatter,
          ),
        ],
      ],
    );
  }
}

/// A past period has no button: a new source starts in the current period by
/// default, so it would not fill the period on screen. A dated income
/// transaction does.
class _NoIncome extends StatelessWidget {
  const _NoIncome({required this.isPast});

  final bool isPast;

  @override
  Widget build(BuildContext context) {
    if (isPast) {
      return const EmptyState(
        compact: true,
        icon: AppIcons.wallet,
        title: 'No income in this period',
        message: 'Tap + and add income dated in this period.',
      );
    }
    return EmptyState(
      compact: true,
      icon: AppIcons.wallet,
      title: 'No income for this period yet',
      message: 'Add an income source to start planning.',
      actionLabel: 'Add income',
      // Pushed on top of Budget, so Back returns here.
      onAction: () => context.push(SettingsScreen.incomePath),
    );
  }
}

class _IncomeBlock extends ConsumerWidget {
  const _IncomeBlock({required this.line, required this.view, super.key});

  final IncomeLine line;
  final BudgetView view;

  static const String _rateHelp =
      'Changes this period only. Later periods start from this rate.';

  bool get _perDay => line.source.payModel == PayModel.perDay;

  /// Saves, and tells the user if it did not work. The screen updates from
  /// the database streams, not from here.
  Future<void> _save(
    BuildContext context,
    Future<void> Function() write,
  ) async {
    try {
      await write();
    } on Object catch (error) {
      debugPrint('Saving income failed: $error');
      if (context.mounted) {
        AppSnackbar.show(context, "We couldn't save that. Please try again.");
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = line.source;
    final entry = line.entry;
    final repository = ref.read(periodIncomeRepositoryProvider);
    final key = view.period.key;
    final amountLabel = _perDay ? 'Daily rate' : 'Amount each month';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          source.name,
          style: AppTextStyles.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          [
            if (_perDay) 'Per day' else 'Fixed',
            // Archived sources cannot be edited, so their workdays are
            // stated here instead of in a field.
            if (source.archived && _perDay) _workdaysText(entry?.units),
            if (source.archived) 'Archived',
          ].join(' · '),
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (source.archived) ...[
          CalculatedField(
            label: amountLabel,
            value: entry?.amount ?? Money.zero,
            formatter: view.formatter,
          ),
        ] else ...[
          AmountField(
            label: amountLabel,
            currencySymbol: view.currencySymbol,
            value: entry?.amount,
            helperText: _rateHelp,
            validator: _amountError,
            onChanged: (amount) {
              if (amount != null && _amountError(amount) == null) {
                _save(
                  context,
                  () => repository.setAmount(key, source.id, amount),
                );
              }
            },
          ),
          if (_perDay) ...[
            const SizedBox(height: AppSpacing.md),
            CountField(
              label: 'Workdays',
              value: entry?.units,
              max: InputValidators.maxUnits,
              onChanged: (units) => _save(
                context,
                () => repository.setUnits(key, source.id, units),
              ),
            ),
          ],
        ],
        const SizedBox(height: AppSpacing.md),
        CalculatedField(
          label: 'Income this period',
          value: line.income,
          formatter: view.formatter,
        ),
      ],
    );
  }

  static String _workdaysText(int? units) => switch (units) {
    null => 'No workdays entered',
    1 => '1 workday',
    _ => '$units workdays',
  };

  static String? _amountError(Money? amount) {
    if (amount == null) {
      return 'Enter an amount, or 0 if there is none.';
    }
    return InputValidators.nonNegativeAmount(amount) == null
        ? null
        : 'Enter an amount of 0 or more.';
  }
}
