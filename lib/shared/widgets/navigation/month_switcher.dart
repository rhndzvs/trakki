import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../buttons/app_icon_button.dart';
import '../display/app_icons.dart';

/// Previous, current, and next budget period. Shows the period's dates,
/// for example "Nov 3 - Dec 2, 2026".
///
/// A null [onPrevious] or [onNext] disables that arrow, for example at the
/// limit of how far back or ahead the user may go.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    required this.start,
    required this.end,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  /// First and last day of the period, both included.
  final DateTime start;
  final DateTime end;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final label = DateFormatter.range(start, end);
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.caretLeft,
          semanticLabel: 'Previous period',
          onPressed: onPrevious,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Semantics(
            label: 'Budget period',
            value: label,
            liveRegion: true,
            excludeSemantics: true,
            child: Text(
              label,
              style: context.textStyles.bodyStrong,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        AppIconButton(
          icon: AppIcons.caretRight,
          semanticLabel: 'Next period',
          onPressed: onNext,
        ),
      ],
    );
  }
}
