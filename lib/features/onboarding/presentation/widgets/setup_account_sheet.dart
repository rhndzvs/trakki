import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/validators/account_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/inputs/account_fields.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';

/// Adds an account during setup, or changes or removes one. It only hands
/// the answer back: nothing is written until setup is finished.
class SetupAccountSheet extends StatefulWidget {
  const SetupAccountSheet({
    required this.formatter,
    required this.onSave,
    super.key,
    this.existing,
    this.onRemove,
  });

  final MoneyFormatter formatter;
  final Account? existing;
  final void Function(String name, String iconKey, Money amount) onSave;
  final VoidCallback? onRemove;

  static Future<void> open(
    BuildContext context, {
    required MoneyFormatter formatter,
    required void Function(String name, String iconKey, Money amount) onSave,
    Account? existing,
    VoidCallback? onRemove,
  }) => AppBottomSheet.showBody<void>(
    context: context,
    builder: (_) => SetupAccountSheet(
      formatter: formatter,
      onSave: onSave,
      existing: existing,
      onRemove: onRemove,
    ),
  );

  @override
  State<SetupAccountSheet> createState() => _SetupAccountSheetState();
}

class _SetupAccountSheetState extends State<SetupAccountSheet> {
  late String _name = widget.existing?.name ?? '';
  late String _iconKey = widget.existing?.iconKey ?? AccountIconKeys.wallet;
  late Money? _amount = widget.existing?.openingAmount;

  void _save() {
    widget.onSave(_name.trim(), _iconKey, _amount!);
    AppBottomSheet.close(context);
  }

  void _remove() {
    widget.onRemove!();
    AppBottomSheet.close(context);
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final amount = existing?.openingAmount;
    final valid =
        AccountValidator.check(
          name: _name,
          iconKey: _iconKey,
          amount: _amount,
        ) ==
        null;
    return AppSheetBody(
      title: existing == null ? 'Add account' : 'Edit account',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            label: 'Save',
            expand: true,
            onPressed: valid ? _save : null,
          ),
          if (widget.onRemove != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Remove',
              variant: AppButtonVariant.text,
              onPressed: _remove,
            ),
          ],
        ],
      ),
      child: AccountFields(
        name: existing?.name ?? '',
        // Empty for a zero, so the user types right away. Left alone, it
        // stays zero.
        amount: (amount?.isZero ?? true) ? null : amount,
        iconKey: _iconKey,
        formatter: widget.formatter,
        onNameChanged: (name) => setState(() => _name = name),
        onAmountChanged: (amount) => setState(() => _amount = amount),
        onIconChanged: (key) => setState(() => _iconKey = key),
      ),
    );
  }
}
