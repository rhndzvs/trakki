import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_text_styles.dart';
import '../../../../../core/money/currencies.dart';
import 'piggy_bank.dart';
import 'tour_steps.dart';

/// Tour page 1: three coins drop one after another into the piggy bank's
/// slot, and the pig dips a little as each one lands. The finished frame is
/// the pig at rest with the last coin half inside the slot.
class WelcomeDemo extends StatelessWidget {
  const WelcomeDemo({required this.step, super.key});

  /// 0 to [TourSteps.full].
  final int step;

  static const int _coins = 3;

  /// Each coin takes this many steps: a drop, then a landing.
  static const int _perCoin = 30;
  static const int _drop = 18;
  static const int _landing = 10;

  /// Steps a coin takes to fade in at the start of its drop.
  static const int _fadeIn = 4;

  static final double _pigLeft =
      (AppTourSize.canvas.width - AppTourSize.piggy.width) / 2;
  static final double _pigTop =
      AppTourSize.canvas.height - AppTourSize.piggy.height - AppSpacing.lg;

  /// Coin top-left when it rests in the slot, about half of it showing.
  static Offset get _rest {
    final slot = PiggyBank.slotCenter;
    return Offset(
      _pigLeft + slot.dx - AppTourSize.coin / 2,
      _pigTop + slot.dy - AppTourSize.coin * 3 / 4,
    );
  }

  /// How far the pig dips, peaking halfway through a landing.
  double get _dip {
    for (var i = 0; i < _coins; i++) {
      final landStart = i * _perCoin + _drop;
      final w = TourSteps.window(step, landStart, landStart + _landing);
      if (w > 0 && w < TourSteps.full) {
        const peak = TourSteps.full ~/ 2;
        return AppTourSize.bounce * (peak - (w - peak).abs()) / peak;
      }
    }
    return 0;
  }

  Widget? _coin(int index) {
    final start = index * _perCoin;
    if (step < start) {
      return null;
    }
    final isLast = index == _coins - 1;
    final fall = TourSteps.window(step, start, start + _drop);
    // Earlier coins sink out of sight into the pig while it dips. The last
    // one stays in the slot for the finished frame.
    final sink = isLast
        ? 0
        : TourSteps.window(step, start + _drop, start + _drop + _landing);
    if (sink == TourSteps.full) {
      return null;
    }
    // Falling speeds up: the distance grows with the square of the time.
    final fallen = fall * fall ~/ TourSteps.full;
    final rest = _rest;
    final top =
        rest.dy -
        AppTourSize.coinDrop * (TourSteps.full - fallen) / TourSteps.full +
        AppTourSize.coin * sink / TourSteps.full;
    final fade = TourSteps.window(step, start, start + _fadeIn);
    return Positioned(
      left: rest.dx,
      top: top,
      child: Opacity(opacity: fade / TourSteps.full, child: const _Coin()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Coins sit behind the pig, so they disappear into the slot.
        for (var i = 0; i < _coins; i++) ?_coin(i),
        Positioned(
          left: _pigLeft,
          top: _pigTop,
          child: PiggyBank(dip: _dip),
        ),
      ],
    );
  }
}

/// A coin with the peso sign.
class _Coin extends StatelessWidget {
  const _Coin();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTourSize.coin,
      height: AppTourSize.coin,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        Currencies.php.symbol,
        style: AppTextStyles.label.copyWith(color: AppColors.onPrimary),
        textHeightBehavior: AppTextStyles.labelHeightBehavior,
      ),
    );
  }
}
