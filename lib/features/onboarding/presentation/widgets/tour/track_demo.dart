import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_text_styles.dart';
import '../../../../../core/money/money.dart';
import '../../../../../domain/calculators/category_status_calculator.dart';
import '../../../../../domain/models/transaction.dart';
import '../../../../../shared/widgets/cards/app_card.dart';
import '../../../../../shared/widgets/display/app_icon.dart';
import '../../../../../shared/widgets/display/app_icons.dart';
import '../../../../../shared/widgets/display/status_chip.dart';
import '../../../../../shared/widgets/display/transaction_tile.dart';
import 'tour_category_row.dart';
import 'tour_demo_data.dart';
import 'tour_guide.dart';
import 'tour_guide_pose.dart';
import 'tour_playback.dart';
import 'tour_steps.dart';

/// Tour page 3: logging as you go, played once. The mascot stands beside the
/// rows and keeps waving, and is happy once the deposit has landed.
class TrackDemo extends StatelessWidget {
  const TrackDemo({required this.clock, required this.today, super.key});

  final TourClock clock;

  /// The day the demo transactions are on, the phone's local day.
  final DateTime today;

  /// When the deposit row reaches its place.
  static final Duration depositLanded = TourSteps.timeOf(
    _TrackCards._depositSlide + _TrackCards._slideSteps,
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: clock.step,
    // Built once and passed through, so a new step never rebuilds her.
    child: RepaintBoundary(
      child: ValueListenableBuilder(
        valueListenable: clock.elapsed,
        builder: (context, elapsed, _) => TourGuide(
          height: AppTourSize.trackGuide,
          pose: clock.isStill
              ? TourGuidePose.trackStill
              : TourGuidePose.track(elapsed, depositLanded: depositLanded),
        ),
      ),
    ),
    builder: (context, step, guide) =>
        _TrackCards(step: step, today: today, guide: guide!),
  );
}

/// The "+" pulses, a Lunch expense slides into the list, and the Wants bar
/// grows while what is left counts down. Then a savings deposit slides in on
/// top and the Savings bar moves forward. Wants stays "On track" the whole
/// time, and Savings never shows a warning.
class _TrackCards extends StatelessWidget {
  const _TrackCards({
    required this.step,
    required this.today,
    required this.guide,
  });

  /// 0 to [TourSteps.full].
  final int step;
  final DateTime today;

  /// The mascot, beside the rows.
  final Widget guide;

  static const String _today = 'Today';

  // The timeline, in steps: pulse, slide in, then the totals follow.
  static const int _lunchPulse = 4;
  static const int _lunchSlide = 18;
  static const int _lunchCount = 28;
  static const int _depositPulse = 50;
  static const int _depositSlide = 62;
  static const int _depositCount = 72;
  static const int _pulseSteps = 12;
  static const int _slideSteps = 14;
  static const int _countSteps = 20;

  /// One transaction row: two lines of text plus the tile's padding.
  static const double _rowHeight = AppSpacing.xxxl + AppSpacing.sm;

  /// How much bigger the "+" grows at the top of a pulse, in percent.
  static const int _pulseGrowth = 15;

  /// 0 to 100 and back to 0 over a pulse.
  int _pulse(int from) {
    final w = TourSteps.window(step, from, from + _pulseSteps);
    if (w == 0 || w == TourSteps.full) {
      return 0;
    }
    const peak = TourSteps.full ~/ 2;
    return (peak - (w - peak).abs()) * TourSteps.full ~/ peak;
  }

  @override
  Widget build(BuildContext context) {
    final wants = TourDemoData.wants;
    final savings = TourDemoData.savings;
    final target = TourDemoData.savingsTarget;

    final spent = TourSteps.money(
      TourDemoData.lunch,
      TourSteps.window(step, _lunchCount, _lunchCount + _countSteps),
    );
    final saved = TourSteps.money(
      TourDemoData.deposit,
      TourSteps.window(step, _depositCount, _depositCount + _countSteps),
    );
    final pulse = _pulse(_lunchPulse) + _pulse(_depositPulse);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              TourCategoryRow(
                category: wants.category,
                amount: wants.amount - spent,
                amountCaption: 'Left',
                progressBasisPoints: spent.basisPointsOf(wants.amount),
                // A welcome screen never shows a warning look.
                chip: const StatusChip(
                  label: 'On track',
                  status: CategoryStatus.ok,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TourCategoryRow(
                category: savings.category,
                amount: saved,
                amountCaption: 'Saved',
                progressBasisPoints: saved.basisPointsOf(target),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            const Expanded(child: Text(_today, style: AppTextStyles.title)),
            _AddButton(growthPercent: _pulseGrowth * pulse ~/ TourSteps.full),
            // Room to grow without leaving the canvas.
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: _rowHeight * 2,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: AppTourSize.trackRowWidth,
                child: _rows(wants, savings),
              ),
              Positioned(
                left: AppTourSize.trackGuideLeft,
                bottom: 0,
                child: guide,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The two transactions, clipped to their own space, so they slide in
  /// beside the mascot and never across her.
  Widget _rows(TourDemoLine wants, TourDemoLine savings) => ClipRect(
    child: Stack(
      children: [
        ?_slideIn(
          from: _lunchSlide,
          // Moves down a row when the newer deposit arrives on top.
          top:
              _rowHeight *
              TourSteps.window(
                step,
                _depositSlide,
                _depositSlide + _slideSteps,
              ) /
              TourSteps.full,
          transaction: _transaction(
            'tour-lunch',
            TourDemoData.lunch,
            wants.category.id,
            TourDemoData.lunchNote,
          ),
          line: wants,
        ),
        ?_slideIn(
          from: _depositSlide,
          top: 0,
          transaction: _transaction(
            'tour-deposit',
            TourDemoData.deposit,
            savings.category.id,
            null,
          ),
          line: savings,
        ),
      ],
    ),
  );

  Transaction _transaction(
    String id,
    Money amount,
    String categoryId,
    String? note,
  ) => Transaction(
    id: id,
    type: TransactionType.expense,
    amount: amount,
    occurredOn: today,
    categoryId: categoryId,
    note: note,
  );

  /// A transaction row that slides in from the right, or nothing before
  /// its time.
  Widget? _slideIn({
    required int from,
    required double top,
    required Transaction transaction,
    required TourDemoLine line,
  }) {
    if (step < from) {
      return null;
    }
    final w = TourSteps.window(step, from, from + _slideSteps);
    return Positioned(
      left: 0,
      right: 0,
      top: top,
      height: _rowHeight,
      child: Opacity(
        opacity: w / TourSteps.full,
        child: Transform.translate(
          offset: Offset(
            AppTourSize.trackRowWidth * (TourSteps.full - w) / TourSteps.full,
            0,
          ),
          child: TransactionTile(
            transaction: transaction,
            category: line.category,
            // The full date does not fit beside the mascot.
            dateLabel: _today,
          ),
        ),
      ),
    );
  }
}

/// The round "+" from the app's Add button, drawn for the demo.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.growthPercent});

  /// 0 at rest, up to the pulse's growth at its peak.
  final int growthPercent;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: (TourSteps.full + growthPercent) / TourSteps.full,
      child: Container(
        width: AppTourSize.addButton,
        height: AppTourSize.addButton,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const AppIcon(AppIcons.plus, color: AppColors.onPrimary),
      ),
    );
  }
}
