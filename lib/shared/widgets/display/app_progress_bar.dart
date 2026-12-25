import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';

/// Progress toward an allocation or target. Level 2 track, [color] fill,
/// fully rounded.
///
/// [basisPoints] is the unclamped progress from the calculator (10000 =
/// 100%). The fill stops at 100%, so text elsewhere still states the exact
/// amount. Null means there is nothing to measure against: an empty bar.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    required this.basisPoints,
    required this.color,
    super.key,
    this.semanticLabel,
  });

  static const int _full = 10000;

  final int? basisPoints;
  final Color color;

  /// Read before the percentage by screen readers, for example "Wants".
  final String? semanticLabel;

  /// Basis points from 0 to 10000. Turned into a fill fraction only for
  /// drawing; no money math happens here.
  int get _clamped => (basisPoints ?? 0).clamp(0, _full);

  @override
  Widget build(BuildContext context) {
    final clamped = _clamped;
    return Semantics(
      label: semanticLabel,
      value: '${clamped ~/ 100}%',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: AppRadius.fullAll,
          child: SizedBox(
            height: AppSpacing.sm,
            child: ColoredBox(
              color: context.colors.surface2,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: clamped / _full),
                duration: AppMotion.durationFor(context),
                curve: AppMotion.curve,
                builder: (context, fraction, _) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: fraction,
                  child: ColoredBox(color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
