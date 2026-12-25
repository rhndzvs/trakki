import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';
import '../display/money_text.dart';

/// A value the app works out, shown so it can never be mistaken for an
/// input (DESIGN.md section 6): Level 2 fill, secondary text, a calculator
/// icon, and no focus or tap.
class CalculatedField extends StatelessWidget {
  const CalculatedField({
    required this.label,
    required Money this.value,
    super.key,
    this.formatter = const MoneyFormatter(),
    this.helperText,
  }) : text = null;

  /// A read-only value that is not money, such as a category's kind, which
  /// can't change once it is created. Same look as a calculated amount.
  const CalculatedField.text({
    required this.label,
    required String this.text,
    super.key,
    this.helperText,
  }) : value = null,
       formatter = const MoneyFormatter();

  final String label;

  /// The amount; null for [CalculatedField.text].
  final Money? value;

  /// The text; null for a money value.
  final String? text;
  final MoneyFormatter formatter;
  final String? helperText;

  String get _shown => text ?? formatter.format(value!);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final helper = helperText;
    final amount = value;
    return Semantics(
      readOnly: true,
      label: label,
      value: _shown,
      hint: helper,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.textStyles.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: AppRadius.smAll,
            ),
            child: Row(
              children: [
                Expanded(
                  child: amount == null
                      ? Text(
                          _shown,
                          style: context.textStyles.bodyStrong.copyWith(
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : MoneyText(
                          amount,
                          style: context.textStyles.bodyStrong,
                          color: colors.textSecondary,
                          formatter: formatter,
                        ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppIcon(
                  AppIcons.calculator,
                  size: AppIconSize.inline,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
          if (helper != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(helper, style: context.textStyles.bodySmall),
          ],
        ],
      ),
    );
  }
}
