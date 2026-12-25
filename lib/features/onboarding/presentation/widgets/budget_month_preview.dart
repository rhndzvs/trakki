import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/section_header.dart';

/// Shows what the picked start day means: the first and last day of
/// [period] as two calendar pages.
class BudgetMonthPreview extends StatelessWidget {
  const BudgetMonthPreview({required this.period, super.key});

  final BudgetPeriod period;

  @override
  Widget build(BuildContext context) {
    final repeats =
        'Starts again every ${DateFormatter.ordinal(period.startDay)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Your budget month'),
        const SizedBox(height: AppSpacing.md),
        // One sentence for screen readers, read again when it changes.
        Semantics(
          container: true,
          liveRegion: true,
          label:
              'Your budget month: ${DateFormatter.day(period.start)} to '
              '${DateFormatter.day(period.end)}. $repeats',
          excludeSemantics: true,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CalendarPage(date: period.start),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: AppIcon(
                      AppIcons.arrowRight,
                      color: context.colors.textSecondary,
                    ),
                  ),
                  _CalendarPage(date: period.end),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                repeats,
                style: context.textStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CalendarPage extends StatelessWidget {
  const _CalendarPage({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppCalendarSize.pageWidth,
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: context.colors.primary,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: _FadingText(
                  DateFormatter.shortMonth(date),
                  style: context.textStyles.title.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: _FadingText(
                '${date.day}',
                style: context.textStyles.display,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fades from the old text to the new one.
class _FadingText extends StatelessWidget {
  const _FadingText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.durationFor(context),
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.curve,
      child: Text(
        text,
        key: ValueKey(text),
        style: style,
        textAlign: TextAlign.center,
      ),
    );
  }
}
