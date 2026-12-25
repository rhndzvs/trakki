import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';
import '../cards/app_card.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';
import '../navigation/app_scaffold.dart';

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
    this.compact = false,
  });

  final String message;
  final String? title;
  final IconData icon;

  /// Shown only when both the label and the callback are given.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A short card for one empty section of a screen, with the icon beside
  /// the text. The default is for a whole empty screen.
  final bool compact;

  @override
  Widget build(BuildContext context) =>
      compact ? _buildCompact(context) : _buildFull(context);

  Widget _icon(
    AppPalette colors, {
    required double size,
    required double padding,
  }) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: colors.primaryContainer,
      shape: BoxShape.circle,
    ),
    child: AppIcon(icon, size: size, color: colors.accent),
  );

  Widget _buildCompact(BuildContext context) {
    final heading = title;
    final label = actionLabel;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _icon(
                context.colors,
                size: AppIconSize.standard,
                padding: AppSpacing.sm,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (heading != null) ...[
                      Text(heading, style: context.textStyles.bodyStrong),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    Text(message, style: context.textStyles.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (label != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: label,
              labelMaxLines: 2,
              onPressed: onAction,
              variant: AppButtonVariant.tonal,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFull(BuildContext context) {
    final heading = title;
    final label = actionLabel;
    // As a whole screen's content, leave room for the Add button so it never
    // sits on the message. Inside a list, the list already leaves that room.
    final insideList = Scrollable.maybeOf(context) != null;
    final clearance = insideList
        ? 0.0
        : AppScaffold.contentBottomPadding(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl)
            .copyWith(bottom: AppSpacing.xl + clearance),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _icon(
              context.colors,
              size: AppIconSize.large,
              padding: AppSpacing.lg,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (heading != null) ...[
              Text(
                heading,
                style: context.textStyles.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              message,
              style: context.textStyles.bodySmall,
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
