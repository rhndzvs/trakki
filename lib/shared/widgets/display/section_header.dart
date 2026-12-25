import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';

/// A section title with an optional text action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    super.key,
    this.actionLabel,
    this.onAction,
  });

  final String title;

  /// Shown only when both the label and the callback are given.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.textStyles.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (label != null && onAction != null) ...[
          const SizedBox(width: AppSpacing.sm),
          AppButton(
            label: label,
            onPressed: onAction,
            variant: AppButtonVariant.text,
          ),
        ],
      ],
    );
  }
}
