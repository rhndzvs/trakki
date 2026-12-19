import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';

/// Draws the placeholder piggy bank from simple rounded shapes: body, ear,
/// snout, eye, legs, tail, and the coin slot. It faces right.
///
/// A placeholder until the real logo exists: replace this painter (and
/// [PiggyPainter.slotCenter] if the slot moves) without touching the demo.
///
/// Geometry is written on a 200 × 150 grid and scaled to the given size.
class PiggyPainter extends CustomPainter {
  const PiggyPainter();

  static const Size _grid = Size(200, 150);

  /// The middle of the coin slot as fractions of the size, so the demo can
  /// drop coins into it.
  static const Offset slotFraction = Offset(0.45, 0.18);

  /// [slotFraction] in a box of [size].
  static Offset slotCenter(Size size) =>
      Offset(size.width * slotFraction.dx, size.height * slotFraction.dy);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _grid.width, size.height / _grid.height);

    final soft = Paint()..color = AppColors.primarySoft;
    final strong = Paint()..color = AppColors.primary;
    final light = Paint()..color = AppColors.primaryContainer;

    // Legs first, so the body sits over their tops.
    for (final x in const [48.0, 74.0, 118.0, 144.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 112, 18, 34),
          const Radius.circular(8),
        ),
        strong,
      );
    }

    // Tail: a short curl on the left.
    canvas.drawPath(
      Path()
        ..moveTo(26, 70)
        ..quadraticBezierTo(4, 62, 12, 48)
        ..quadraticBezierTo(20, 38, 26, 52),
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // Body.
    canvas.drawOval(const Rect.fromLTWH(22, 18, 156, 112), soft);

    // Ear, a rounded triangle near the top right.
    canvas.drawPath(
      Path()
        ..moveTo(122, 30)
        ..quadraticBezierTo(132, -2, 156, 12)
        ..quadraticBezierTo(160, 30, 148, 42)
        ..close(),
      strong,
    );

    // Snout with two nostrils.
    final snout = RRect.fromRectAndRadius(
      const Rect.fromLTWH(164, 56, 32, 34),
      const Radius.circular(14),
    );
    canvas
      ..drawRRect(snout, strong)
      ..drawCircle(const Offset(176, 73), 3.5, light)
      ..drawCircle(const Offset(186, 73), 3.5, light);

    // Eye: a highlight ring around a dark pupil.
    canvas
      ..drawCircle(const Offset(146, 54), 8, light)
      ..drawCircle(
        const Offset(147, 55),
        4.5,
        Paint()..color = AppColors.onPrimaryContainer,
      );

    // Cheek.
    canvas.drawOval(const Rect.fromLTWH(130, 74, 22, 12), light);

    // Coin slot on the back.
    final slot = Offset(
      _grid.width * slotFraction.dx,
      _grid.height * slotFraction.dy,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: slot, width: 44, height: 9),
          const Radius.circular(4.5),
        ),
        strong,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(PiggyPainter oldDelegate) => false;
}
