import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/messages/validation_messages.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/calculated_field.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/messages/name_list.dart';
import '../../../domain/plan/plan_domain.dart';
import 'days_field.dart';

/// The month's one big figure, "left to spend", then the allowance it comes
/// from and the daily rate and internship days that set it.
class MonthHeroCard extends StatefulWidget {
  const MonthHeroCard({super.key, required this.view, required this.onChanged});

  final PlanMonthView view;
  final ValueChanged<PlanMonth> onChanged;

  @override
  State<MonthHeroCard> createState() => _MonthHeroCardState();
}

class _MonthHeroCardState extends State<MonthHeroCard> {
  late final _rate = TextEditingController(
    text: _month.dailyRate == null
        ? ''
        : Formatters.editableAmount(_month.dailyRate!),
  );
  late final _days = TextEditingController(text: '${_month.workdays}');

  PlanMonth get _month => widget.view.month;

  @override
  void dispose() {
    _rate.dispose();
    _days.dispose();
    super.dispose();
  }

  void _rateChanged(String text) {
    // An empty rate is allowed: the month simply has no allowance yet.
    if (text.trim().isEmpty) {
      widget.onChanged(_month.copyWith(dailyRate: () => null));
      return;
    }
    final r = parseMoney(text);
    if (r.isOk) widget.onChanged(_month.copyWith(dailyRate: () => r.value));
  }

  @override
  Widget build(BuildContext context) {
    final rate = _month.dailyRate;
    // The categories "left to spend" comes from, as the user named them.
    final spending = [
      for (final r in widget.view.result.categories)
        if (r.category.kind == CategoryKind.percent) r.category.name,
    ];
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The hero figure sits on the light pink tint; the inputs below
          // stay on white, so editable fields keep their usual look.
          ColoredBox(
            color: AppColors.primaryTint,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: _LeftToSpend(
                left: widget.view.result.leftToSpend,
                hasRate: rate != null,
                spending: spending,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Allowance',
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                CalculatedField(
                  label: 'Monthly allowance',
                  value: Formatters.currency(widget.view.result.income),
                  detail: rate == null
                      ? 'Daily rate not set yet'
                      : '${Formatters.currency(rate)} × ${_month.workdays} days',
                ),
                const SizedBox(height: AppSpacing.lg),
                MoneyField(
                  controller: _rate,
                  label: 'Daily rate',
                  helper: rate == null
                      ? 'Add your daily rate to plan this month.'
                      : null,
                  validator: (text) {
                    if ((text ?? '').trim().isEmpty) return null;
                    final r = parseMoney(text!);
                    return r.isOk ? null : ValidationMessages.money(r.error!);
                  },
                  onChanged: _rateChanged,
                ),
                const SizedBox(height: AppSpacing.lg),
                DaysField(
                  controller: _days,
                  label: 'Internship days',
                  max: widget.view.span.dayCount,
                  helper:
                      'Starts as the weekdays in this month. Change it for '
                      'holidays or days off.',
                  onValid: (d) =>
                      widget.onChanged(_month.copyWith(workdays: d)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Left to spend" with the hero number, or how far over it is.
class _LeftToSpend extends StatelessWidget {
  const _LeftToSpend({
    required this.left,
    required this.hasRate,
    required this.spending,
  });

  final int left;
  final bool hasRate;

  /// Names of the percentage categories, in order.
  final List<String> spending;

  /// Muted text that keeps AA contrast on the pink tint.
  static final _onTint = AppTextStyles.label.copyWith(
    color: AppColors.mutedOnTint,
  );

  @override
  Widget build(BuildContext context) {
    final over = left < 0;
    final label = over ? 'Over budget by' : 'Left to spend';
    final value = Formatters.currency(left.abs());
    final names = nameList(spending);
    final budgets = switch (spending.length) {
      1 => 'its budget',
      2 => 'their two budgets together',
      _ => 'their budgets together',
    };
    final caption = !hasRate
        ? 'Add your daily rate below to plan this month.'
        : over
        ? '$names spending is more than $budgets.'
        : 'What is left in your $names ${spending.length == 1 ? 'budget' : 'budgets'}.';

    return Semantics(
      container: true,
      label: '$label: $value. $caption',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                over
                    ? Icons.error_rounded
                    : Icons.account_balance_wallet_rounded,
                size: 20,
                color: over ? AppColors.error : AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(label, style: _onTint)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Shrinks very large amounts instead of wrapping them.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.heroValue.copyWith(
                color: over ? AppColors.error : null,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(caption, style: _onTint),
        ],
      ),
    );
  }
}
