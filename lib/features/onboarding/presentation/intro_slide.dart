import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// One intro slide: an icon as the illustration, a title, a sentence or two,
/// and optional extra content.
class IntroSlide extends StatelessWidget {
  const IntroSlide({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.extra,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: const BoxDecoration(
                color: AppColors.calculatedTint,
                shape: BoxShape.circle,
              ),
              // Empty-state sized: it stands in for an illustration.
              child: Icon(
                icon,
                size: AppSpacing.xxxl,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Semantics(
              header: true,
              child: Text(
                title,
                style: AppTextStyles.screenTitle,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              body,
              style: AppTextStyles.body.copyWith(color: AppColors.mutedOnTint),
              textAlign: TextAlign.center,
            ),
            if (extra != null) ...[
              const SizedBox(height: AppSpacing.xl),
              extra!,
            ],
          ],
        ),
      ),
    );
  }
}
