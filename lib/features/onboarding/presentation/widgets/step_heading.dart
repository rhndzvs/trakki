import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';

/// The question at the top of each setup step, with an optional one-line
/// hint.
class StepHeading extends StatelessWidget {
  const StepHeading({required this.title, super.key, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.textStyles.headline),
        ),
        if (hint case final hint?) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(hint, style: context.textStyles.bodySmall),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
      ],
    );
  }
}
