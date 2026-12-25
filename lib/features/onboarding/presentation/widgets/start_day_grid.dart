import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_elevation.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../shared/widgets/cards/app_card.dart';

/// Every day a budget month can start on, seven to a row like a calendar.
class StartDayGrid extends StatelessWidget {
  const StartDayGrid({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const first = AppSettings.minPeriodStartDay;
    const last = AppSettings.maxPeriodStartDay;
    const columns = AppCalendarSize.columns;
    return AppCard(
      // Narrow sides: on a small phone every dp goes to the touch targets.
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          for (var row = first; row <= last; row += columns)
            Row(
              children: [
                for (var day = row; day < row + columns; day++)
                  Expanded(
                    child: day <= last
                        ? _DayButton(
                            day: day,
                            selected: day == selected,
                            onTap: () => onChanged(day),
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// One day. The whole cell can be tapped, not only the circle.
class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.durationFor(context);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Day $day',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        splashColor: AppElevation.pressedOverlay,
        highlightColor: AppElevation.pressedOverlay,
        child: SizedBox(
          height: AppSpacing.minTouchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              curve: AppMotion.curve,
              width: AppCalendarSize.dayCircle,
              height: AppCalendarSize.dayCircle,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.primary : null,
              ),
              // Shrinks a number only when large text would not fit.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: AppMotion.curve,
                  style: selected
                      ? AppTextStyles.bodyStrong.copyWith(
                          color: AppColors.onPrimary,
                        )
                      : AppTextStyles.body,
                  child: Text(
                    '$day',
                    textHeightBehavior: AppTextStyles.labelHeightBehavior,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
