import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_palette.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_text_styles.dart';

/// A small speech bubble, like a card, with a tail at its bottom left.
/// [scale] pops it in and out from the tail.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({required this.text, super.key, this.scale = 1});

  final String text;
  final double scale;

  @override
  Widget build(BuildContext context) => Transform.scale(
    scale: scale,
    alignment: Alignment.bottomLeft,
    child: CustomPaint(
      painter: _BubblePainter(
        fill: context.colors.surface1,
        outline: context.colors.outline,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm + AppTourSize.bubbleTail,
        ),
        child: Text(
          text,
          style: context.textStyles.headline.copyWith(
            color: context.colors.accent,
          ),
          textHeightBehavior: AppTextStyles.labelHeightBehavior,
        ),
      ),
    ),
  );
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.fill, required this.outline});

  final Color fill;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = AppTourSize.bubbleTail;
    final bottom = size.height - tail;
    final body = Path()
      ..addRRect(
        AppRadius.smAll.toRRect(Rect.fromLTWH(0, 0, size.width, bottom)),
      );
    // Starts inside the body, so the two join without a line between them.
    final pointer = Path()
      ..moveTo(AppRadius.sm, bottom - tail)
      ..lineTo(AppSpacing.xs, size.height)
      ..lineTo(AppRadius.sm + tail * 2, bottom - tail)
      ..close();
    final shape = Path.combine(PathOperation.union, body, pointer);
    canvas
      ..drawPath(shape, Paint()..color = fill)
      ..drawPath(
        shape,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppStroke.hairline,
      );
  }

  @override
  bool shouldRepaint(_BubblePainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.outline != outline;
}
