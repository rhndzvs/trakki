import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../buttons/app_button.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// What a screen shows when there is nothing to show yet. Says what to do
/// next, and can offer one action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    super.key,
    this.title,
    this.icon = AppIcons.piggyBank,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final IconData icon;

  /// Shown only when both the label and the callback are given.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final heading = title;
    final label = actionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: AppIcon(
                icon,
                size: AppIconSize.large,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (heading != null) ...[
              Text(
                heading,
                style: AppTextStyles.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              message,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (label != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: label,
                onPressed: onAction,
                variant: AppButtonVariant.tonal,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
