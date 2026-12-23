import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/budget_calculator.dart';
import '../../../../domain/calculators/category_status_calculator.dart';
import '../../../../domain/calculators/plan_check.dart';
import '../../../../domain/models/allocation.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/validators/input_validators.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_segmented_control.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/inputs/count_field.dart';
import '../../../../shared/widgets/inputs/percent_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../providers/budget_summary_provider.dart';

/// Edits one category's allocation (and quantity, for rate × quantity
/// categories) for the period being viewed. Every change is checked with
/// [PlanChecker] before Save is allowed.
class AllocationSheet extends ConsumerStatefulWidget {
  const AllocationSheet({required this.category, super.key});

  final Category category;

  static Future<void> open(BuildContext context, Category category) =>
      AppBottomSheet.show<void>(
        context: context,
        title: category.name,
        child: AllocationSheet(category: category),
      );

  @override
  ConsumerState<AllocationSheet> createState() => _AllocationSheetState();
}

class _AllocationSheetState extends ConsumerState<AllocationSheet> {
  late AllocationMode _mode;

  /// Basis points in percent mode, centavos in fixed mode. Null while the
  /// field is empty or invalid.
  int? _value;
  int? _units;

  /// False while the quantity field shows an error: [_units] then still
  /// holds the last valid number, which is not what the screen shows.
  bool _unitsValid = true;

  /// This period's price per unit (rate × quantity only). Null while the
  /// field is empty or invalid, which blocks Save.
  Money? _unitRate;
  bool _saving = false;
  bool _saveFailed = false;

  Category get _category => widget.category;
  bool get _isRateQuantity => _category.kind == CategoryKind.rateQuantity;

  Allocation? _saved(BudgetView view) => BudgetCalculator.allocationFor(
    _category.id,
    view.period.key,
    view.allocations,
  );

  @override
  void initState() {
    super.initState();
    final view = ref.read(budgetSummaryProvider).value;
    final saved = view == null ? null : _saved(view);
    _mode = saved?.mode ?? AllocationMode.percent;
    _value = saved?.value;
    _units = saved?.units;
    _unitRate = _startRate(saved);
  }

  /// The period's saved rate, or the category default when the period has
  /// no allocation (or rate) yet.
  Money? _startRate(Allocation? saved) =>
      _isRateQuantity ? saved?.unitRate ?? _category.unitRate : null;

  /// Nothing is converted between modes: the field starts from the saved
  /// value only when it was saved in the chosen mode.
  void _selectMode(AllocationMode mode, Allocation? saved) {
    setState(() {
      _mode = mode;
      _value = saved?.mode == mode ? saved!.value : null;
    });
  }

  Future<void> _save(BudgetView view, Allocation? saved) async {
    final value = _value;
    if (value == null) {
      return;
    }
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref.read(saveAllocationProvider)(
        periodKey: view.period.key,
        categoryId: _category.id,
        mode: _mode,
        value: value,
        setUnits: _isRateQuantity && _units != saved?.units,
        units: _units,
        // Written only when it differs from what this period has saved.
        unitRate: _isRateQuantity && _unitRate != saved?.unitRate
            ? _unitRate
            : null,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      debugPrint('Saving the allocation failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(budgetSummaryProvider).value;
    if (view == null) {
      return const SizedBox.shrink();
    }
    final saved = _saved(view);
    final value = _value;
    final check = value == null
        ? null
        : PlanChecker.check(
            periodKey: view.period.key,
            allocations: view.allocations,
            totalIncome: view.summary.totalIncome,
            categoryId: _category.id,
            mode: _mode,
            value: value,
          );
    // The rate is never part of the plan check; it only has to be valid.
    final rateReady = !_isRateQuantity || _unitRate != null;
    final canSave =
        check != null && check.allowed && rateReady && _unitsValid && !_saving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSegmentedControl<AllocationMode>(
          segments: const [
            AppSegment(value: AllocationMode.percent, label: 'Percent'),
            AppSegment(value: AllocationMode.fixed, label: 'Fixed amount'),
          ],
          selected: _mode,
          onChanged: (mode) => _selectMode(mode, saved),
        ),
        const SizedBox(height: AppSpacing.lg),
        _valueField(view, saved),
        const SizedBox(height: AppSpacing.md),
        CalculatedField(
          label: 'This comes to',
          value: check?.amount ?? Money.zero,
          formatter: view.formatter,
        ),
        const SizedBox(height: AppSpacing.md),
        CalculatedField(
          label: 'Unallocated after this change',
          value: check?.unallocated ?? view.summary.unallocated,
          formatter: view.formatter,
        ),
        ..._planWarning(view, check),
        if (_isRateQuantity) ..._quantityFields(view, saved),
        if (_category.kind == CategoryKind.savings) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            'Any leftover money is added on top of this when '
            '"Add leftover to savings" is on.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (_saveFailed) ...[
          const SizedBox(height: AppSpacing.md),
          const WarningBanner(
            message: "We couldn't save that. Please try again.",
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Save',
          expand: true,
          isLoading: _saving,
          onPressed: canSave ? () => _save(view, saved) : null,
        ),
      ],
    );
  }

  Widget _valueField(BudgetView view, Allocation? saved) {
    final savedValue = saved?.mode == _mode ? saved!.value : null;
    return switch (_mode) {
      AllocationMode.percent => PercentField(
        // A new field per mode, so switching starts it fresh.
        key: const ValueKey(AllocationMode.percent),
        label: 'Percent of income',
        value: savedValue,
        onChanged: (bp) => setState(() => _value = bp),
      ),
      AllocationMode.fixed => AmountField(
        key: const ValueKey(AllocationMode.fixed),
        label: 'Amount',
        currencySymbol: view.currencySymbol,
        value: savedValue == null ? null : Money(savedValue),
        validator: (amount) =>
            amount == null ? 'Enter an amount, or 0 if there is none.' : null,
        onChanged: (amount) => setState(() => _value = amount?.minor),
      ),
    };
  }

  /// The excess comes from `overAllocatedBy`, never the unallocated value.
  List<Widget> _planWarning(BudgetView view, PlanCheck? check) {
    if (check == null ||
        check.validationError != null ||
        !check.isOverAllocated) {
      return const [];
    }
    final over = view.formatter.format(check.overAllocatedBy);
    final improves = check.overAllocatedBy < check.wasOverAllocatedBy;
    // An untouched value on an already-over plan needs no banner here: the
    // screen's own banner already says it.
    if (check.allowed && !improves) {
      return const [];
    }
    return [
      const SizedBox(height: AppSpacing.md),
      if (check.allowed)
        WarningBanner(
          tone: WarningBannerTone.warning,
          message: 'Your budget is still $over over your income.',
        )
      else
        WarningBanner(message: 'This puts your budget $over over your income.'),
    ];
  }

  List<Widget> _quantityFields(BudgetView view, Allocation? saved) {
    final actual = CategoryStatusCalculator.actual(
      category: _category,
      period: view.period,
      allocation: Allocation(
        id: 'preview',
        periodKey: view.period.key,
        categoryId: _category.id,
        mode: _mode,
        value: _value ?? 0,
        // While the field shows an error, the cost uses no quantity rather
        // than the last valid one.
        units: _unitsValid ? _units : null,
        unitRate: _unitRate,
      ),
      transactions: const [],
    );
    return [
      const SizedBox(height: AppSpacing.lg),
      AmountField(
        label: _rateLabel(_category.unitLabel),
        currencySymbol: view.currencySymbol,
        value: _startRate(saved),
        helperText:
            'Changes this period only. Later periods start from '
            'this rate.',
        validator: (amount) => amount == null ? 'Enter an amount.' : null,
        onChanged: (rate) => setState(() => _unitRate = rate),
      ),
      const SizedBox(height: AppSpacing.md),
      CountField(
        label: _quantityLabel(_category.unitLabel),
        value: _units,
        max: InputValidators.maxUnits,
        onChanged: (units) => setState(() => _units = units),
        onValidityChanged: (valid) {
          if (valid != _unitsValid) {
            setState(() => _unitsValid = valid);
          }
        },
      ),
      const SizedBox(height: AppSpacing.md),
      CalculatedField(
        label: 'Actual cost',
        value: actual,
        formatter: view.formatter,
      ),
    ];
  }

  /// "onsite day" → "Cost per onsite day". "Cost per unit" without a label.
  static String _rateLabel(String? unitLabel) {
    final label = unitLabel?.trim() ?? '';
    return 'Cost per ${label.isEmpty ? 'unit' : label}';
  }

  /// "onsite day" → "Onsite days". "Quantity" when there is no unit label.
  static String _quantityLabel(String? unitLabel) {
    if (unitLabel == null || unitLabel.trim().isEmpty) {
      return 'Quantity';
    }
    final label = unitLabel.trim();
    return '${label[0].toUpperCase()}${label.substring(1)}s';
  }
}
