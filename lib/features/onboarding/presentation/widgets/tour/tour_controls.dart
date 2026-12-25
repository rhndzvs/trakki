import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';
import '../../../../../shared/widgets/buttons/app_button.dart';

/// The tour's bottom row. Pages 1 and 2: Skip on the left, Next on the
/// right. The last page: one centered "Get started". Skip and Get started
/// both open the name step.
class TourControls extends StatelessWidget {
  const TourControls({
    required this.isLastPage,
    required this.onNext,
    required this.onFinish,
    super.key,
  });

  final bool isLastPage;
  final VoidCallback onNext;

  /// Skip and Get started.
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    if (isLastPage) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxSingleButtonWidth,
          ),
          child: AppButton(
            label: 'Get started',
            onPressed: onFinish,
            expand: true,
          ),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: AppButton(
            label: 'Skip',
            variant: AppButtonVariant.text,
            onPressed: onFinish,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: AppButton(label: 'Next', onPressed: onNext),
        ),
      ],
    );
  }
}
