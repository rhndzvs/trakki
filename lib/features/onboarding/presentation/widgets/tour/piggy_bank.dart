import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';
import 'piggy_painter.dart';

/// The placeholder piggy bank logo. [dip] moves it down a few dp, for the
/// small bounce when a coin lands. Replace [PiggyPainter] to swap in the
/// real logo.
class PiggyBank extends StatelessWidget {
  const PiggyBank({super.key, this.dip = 0});

  final double dip;

  /// Where the coin slot is, inside a [PiggyBank] of [AppTourSize.piggy].
  static Offset get slotCenter => PiggyPainter.slotCenter(AppTourSize.piggy);

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, dip),
      child: const CustomPaint(
        size: AppTourSize.piggy,
        painter: PiggyPainter(),
      ),
    );
  }
}
