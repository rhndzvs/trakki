import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_text_styles.dart';
import '../../../../../shared/widgets/cards/app_card.dart';
import '../../../../../shared/widgets/display/money_text.dart';
import 'tour_category_row.dart';
import 'tour_demo_data.dart';
import 'tour_guide_peek.dart';
import 'tour_guide_pose.dart';
import 'tour_playback.dart';
import 'tour_steps.dart';

/// Tour page 2: a month's income split into categories, played once. The
/// mascot rises from behind the income card and keeps bobbing with her paws
/// on its edge.
class PlanDemo extends StatelessWidget {
  const PlanDemo({required this.clock, super.key});

  final TourClock clock;

  Widget _mascot(Widget Function(TourPeekPose pose) builder) => Positioned.fill(
    child: RepaintBoundary(
      child: ValueListenableBuilder(
        valueListenable: clock.elapsed,
        builder: (context, elapsed, _) => builder(
          clock.isStill ? TourPeekPose.still : TourPeekPose.at(elapsed),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _mascot((pose) => TourGuidePeek(pose: pose)),
      Positioned(
        left: 0,
        right: 0,
        top: AppTourSize.peekEdge,
        child: ValueListenableBuilder(
          valueListenable: clock.step,
          builder: (context, step, _) => _PlanCards(step: step),
        ),
      ),
      _mascot((pose) => TourGuidePeek.paws(pose: pose)),
    ],
  );
}

/// The income card, then the four Intern starter categories. They appear one
/// after another, each counting up to its amount while its bar fills to its
/// share, then the unallocated rest fades in. Every amount is exact on the
/// finished frame (PRD 6.5).
class _PlanCards extends StatelessWidget {
  const _PlanCards({required this.step});

  /// 0 to [TourSteps.full].
  final int step;

  /// Row `i` starts at `_firstRow + i * _rowGap` and counts up over
  /// `_countUp` steps; it fades in over the first `_fadeIn` of them.
  static const int _firstRow = 4;
  static const int _rowGap = 16;
  static const int _countUp = 22;
  static const int _fadeIn = 6;

  /// The Unallocated line fades in last.
  static const int _leftoverFrom = 76;
  static const int _leftoverTo = 90;

  Widget _row(int index, TourDemoLine line) {
    final from = _firstRow + index * _rowGap;
    final counted = TourSteps.window(step, from, from + _countUp);
    final shown = TourSteps.window(step, from, from + _fadeIn);
    return Opacity(
      opacity: shown / TourSteps.full,
      child: TourCategoryRow(
        category: line.category,
        amount: TourSteps.money(line.amount, counted),
        progressBasisPoints: TourSteps.scale(line.shareBasisPoints, counted),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = TourDemoData.plan;
    final leftover = TourSteps.window(step, _leftoverFrom, _leftoverTo);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Total income',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const MoneyText(TourDemoData.income, style: AppTextStyles.title),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              for (final (i, line) in plan.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                _row(i, line),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Opacity(
          opacity: leftover / TourSteps.full,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Unallocated', style: AppTextStyles.bodyStrong),
                ),
                MoneyText(TourDemoData.unallocated),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
