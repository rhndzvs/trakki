import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';

/// The title and one-line intro at the top of each onboarding step.
class StepHeading extends StatelessWidget {
  const StepHeading({required this.title, required this.intro, super.key});

  final String title;
  final String intro;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: AppTextStyles.headline),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(intro, style: AppTextStyles.bodySmall),
        const SizedBox(height: AppSpacing.sectionGap),
      ],
    );
  }
}
