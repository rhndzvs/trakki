import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../domain/models/account.dart';
import '../display/app_icons.dart';
import 'app_choice_chip.dart';

/// Picks one account from chips, under a label.
class AccountPicker extends StatelessWidget {
  const AccountPicker({
    required this.label,
    required this.choices,
    required this.selectedId,
    required this.onSelected,
    super.key,
    this.onNone,
    this.undecided = false,
    this.message,
  });

  final String label;
  final List<Account> choices;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  /// Adds a last chip, "None", which is selected while [selectedId] is null.
  final VoidCallback? onNone;

  /// The user still has to choose, so "None" is not selected either.
  final bool undecided;

  /// Shown under the chips, for example what is still missing.
  final String? message;

  static const String noneLabel = 'None';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: context.textStyles.label),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final account in choices)
            AppChoiceChip(
              label: account.name,
              selected: account.id == selectedId,
              icon: AppIcons.forAccountKey(account.iconKey),
              iconColor: context.colors.accent,
              onSelected: () => onSelected(account.id),
            ),
          if (onNone case final onNone?)
            AppChoiceChip(
              label: noneLabel,
              selected: selectedId == null && !undecided,
              onSelected: onNone,
            ),
        ],
      ),
      if (message case final message?) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(message, style: context.textStyles.bodySmall),
      ],
    ],
  );
}
