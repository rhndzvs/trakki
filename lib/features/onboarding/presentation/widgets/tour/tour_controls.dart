import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';
import '../../../../../shared/widgets/buttons/app_button.dart';
import '../../../../backup/presentation/providers/backup_flow_provider.dart';

/// The tour's bottom row. Pages 1 and 2: Skip on the left, Next on the
/// right. The last page: one centered "Get started". Skip and Get started
/// both open the name step. Every button clears an old backup error, and
/// all of them wait while a backup is being read.
class TourControls extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(backupFlowProvider.select((f) => f.busy != null));
    VoidCallback? clearingError(VoidCallback action) => busy
        ? null
        : () {
            ref.read(backupFlowProvider.notifier).clearError();
            action();
          };

    if (isLastPage) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxSingleButtonWidth,
          ),
          child: AppButton(
            label: 'Get started',
            onPressed: clearingError(onFinish),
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
            onPressed: clearingError(onFinish),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: AppButton(label: 'Next', onPressed: clearingError(onNext)),
        ),
      ],
    );
  }
}
