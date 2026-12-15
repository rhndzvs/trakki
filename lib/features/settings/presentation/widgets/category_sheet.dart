import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/category_style_keys.dart';
import '../../../../domain/usecases/category_actions.dart';
import '../../../../domain/validators/category_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_segmented_control.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/inputs/color_picker.dart';
import '../../../../shared/widgets/inputs/icon_picker.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../providers/settings_providers.dart';

/// Adds a category, or edits one ([existing]) with a way to archive it.
///
/// Every rule comes from `CategoryActions.check`, which also runs before
/// writing, so Save is enabled only when the save can succeed. The form
/// keeps its own state and starts from [existing] once, so data streaming
/// in never overwrites what the user is typing.
class CategorySheet extends ConsumerStatefulWidget {
  const CategorySheet({super.key, this.existing});

  final Category? existing;

  static Future<void> open(BuildContext context, {Category? existing}) async {
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => CategorySheet(existing: existing),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static const String rateHelper =
      'Used when a new period has no earlier rate. Periods that already have '
      'a rate keep it.';

  static const String archiveQuestion =
      'Archive this category? Its history stays and you can restore it '
      'later.';

  static String messageFor(CategoryValidationError error) => switch (error) {
    CategoryValidationError.nameEmpty => 'Enter a name.',
    CategoryValidationError.nameTooLong =>
      'Keep the name to ${CategoryValidator.maxNameLength} characters or '
          'fewer.',
    CategoryValidationError.unknownIcon => 'Choose an icon.',
    CategoryValidationError.unknownColor => 'Choose a color.',
    CategoryValidationError.rateMissing ||
    CategoryValidationError.rateNegative => 'Enter a cost of 0 or more.',
    CategoryValidationError.unitLabelEmpty => 'Enter a unit name.',
    CategoryValidationError.unitLabelTooLong =>
      'Keep the unit name to ${CategoryValidator.maxUnitLabelLength} '
          'characters or fewer.',
    CategoryValidationError.kindChanged =>
      "The kind can't change once a category exists.",
    CategoryValidationError.orderMismatch => 'Please try again.',
  };

  @override
  ConsumerState<CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<CategorySheet> {
  late CategoryKind _kind = widget.existing?.kind ?? CategoryKind.spending;
  late String _name = widget.existing?.name ?? '';
  late String _iconKey = widget.existing?.iconKey ?? CategoryIconKeys.wallet;
  late String _colorKey = widget.existing?.colorKey ?? CategoryColorKeys.pink;
  late Money? _rate = widget.existing?.unitRate;
  late String _unitLabel = widget.existing?.unitLabel ?? '';

  bool _saving = false;
  bool _failed = false;
  bool _confirmingArchive = false;

  bool get _editing => widget.existing != null;
  bool get _isRate => _kind == CategoryKind.rateQuantity;

  CategoryDraft get _draft => CategoryDraft(
    name: _name,
    kind: _kind,
    iconKey: _iconKey,
    colorKey: _colorKey,
    unitRate: _rate,
    unitLabel: _unitLabel,
  );

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await action();
      if (mounted) {
        Navigator.of(context).pop(done);
      }
    } on Object catch (error) {
      debugPrint('Saving the category failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
          _confirmingArchive = false;
        });
      }
    }
  }

  void _save() {
    final actions = ref.read(categoryActionsProvider);
    final existing = widget.existing;
    _run(
      () => existing == null
          ? actions.add(_draft)
          : actions.edit(existing.id, _draft),
      existing == null ? 'Category added' : 'Saved changes',
    );
  }

  void _archive() => _run(
    () => ref.read(categoryActionsProvider).archive(widget.existing!.id),
    'Archived',
  );

  @override
  Widget build(BuildContext context) {
    final error = CategoryActions.check(_draft);
    return AppSheetBody(
      title: _editing ? 'Edit category' : 'Add category',
      footer: _footer(canSave: error == null),
      child: _form(error),
    );
  }

  /// The error to show under a field, only once that field has something
  /// typed or for the rule that belongs to it.
  String? _errorFor(
    CategoryValidationError? error,
    Set<CategoryValidationError> fieldErrors,
  ) => error != null && fieldErrors.contains(error)
      ? CategorySheet.messageFor(error)
      : null;

  Widget _form(CategoryValidationError? error) {
    final symbol = ref.watch(settingsCurrencyProvider)?.symbol ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_editing)
          CalculatedField.text(
            label: 'Kind',
            text: categoryKindLabel(_kind),
            helperText: "The kind can't change once a category exists.",
          )
        else
          AppSegmentedControl<CategoryKind>(
            segments: const [
              AppSegment(value: CategoryKind.spending, label: 'Spending'),
              AppSegment(value: CategoryKind.savings, label: 'Savings'),
              AppSegment(
                value: CategoryKind.rateQuantity,
                label: 'Per-unit cost',
              ),
            ],
            selected: _kind,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: 'Name',
          value: widget.existing?.name ?? '',
          textCapitalization: TextCapitalization.sentences,
          validator: (text) {
            final trimmed = text.trim();
            if (trimmed.isEmpty) {
              return CategorySheet.messageFor(
                CategoryValidationError.nameEmpty,
              );
            }
            return trimmed.length > CategoryValidator.maxNameLength
                ? CategorySheet.messageFor(CategoryValidationError.nameTooLong)
                : null;
          },
          onChanged: (text) => setState(() => _name = text),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Icon', style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        IconPicker(
          selected: _iconKey,
          onChanged: (key) => setState(() => _iconKey = key),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Color', style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        ColorPicker(
          selected: _colorKey,
          onChanged: (key) => setState(() => _colorKey = key),
        ),
        if (_isRate) ..._rateFields(error, symbol),
      ],
    );
  }

  List<Widget> _rateFields(CategoryValidationError? error, String symbol) => [
    const SizedBox(height: AppSpacing.lg),
    AmountField(
      label: 'Default cost per unit',
      currencySymbol: symbol,
      value: widget.existing?.unitRate,
      helperText: CategorySheet.rateHelper,
      errorText: _rate != null && _rate!.isNegative
          ? CategorySheet.messageFor(CategoryValidationError.rateNegative)
          : null,
      validator: (amount) => amount == null
          ? CategorySheet.messageFor(CategoryValidationError.rateMissing)
          : null,
      onChanged: (amount) => setState(() => _rate = amount),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppTextField(
      label: 'Unit name',
      hintText: 'onsite day',
      value: widget.existing?.unitLabel ?? '',
      errorText: _unitLabel.isEmpty
          ? null
          : _errorFor(error, const {CategoryValidationError.unitLabelTooLong}),
      validator: (text) => text.trim().isEmpty
          ? CategorySheet.messageFor(CategoryValidationError.unitLabelEmpty)
          : null,
      onChanged: (text) => setState(() => _unitLabel = text),
    ),
  ];

  Widget _footer({required bool canSave}) {
    if (_confirmingArchive) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const WarningBanner(
            tone: WarningBannerTone.warning,
            message: CategorySheet.archiveQuestion,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Keep it',
                  variant: AppButtonVariant.tonal,
                  expand: true,
                  onPressed: _saving
                      ? null
                      : () => setState(() => _confirmingArchive = false),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'Archive',
                  icon: AppIcons.archive,
                  expand: true,
                  isLoading: _saving,
                  onPressed: _archive,
                ),
              ),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_failed) ...[
          const WarningBanner(
            message:
                "We couldn't save that. Nothing was changed. Please try "
                'again.',
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(
          label: 'Save',
          expand: true,
          isLoading: _saving,
          onPressed: canSave && !_saving ? _save : null,
        ),
        if (_editing)
          AppButton(
            label: 'Archive',
            icon: AppIcons.archive,
            variant: AppButtonVariant.text,
            onPressed: _saving
                ? null
                : () => setState(() => _confirmingArchive = true),
          ),
      ],
    );
  }
}
