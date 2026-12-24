import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/display/app_progress_bar.dart';

/// "Step 2 of 5" over a bar that fills up. Screen readers hear only the
/// step, not the bar's percentage.
class SetupProgress extends StatelessWidget {
  const SetupProgress({required this.current, required this.count, super.key});

  static const int _fullBar = 10000;

  /// Zero-based.
  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    final text = 'Step ${current + 1} of $count';
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text, style: AppTextStyles.label, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            AppProgressBar(
              basisPoints: (current + 1) * _fullBar ~/ count,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
