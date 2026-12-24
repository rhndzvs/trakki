import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';
import 'tour_guide_images.dart';
import 'tour_guide_pose.dart';

/// The mascot peeking over the top edge of a card. Two parts sandwich the
/// card: the whole picture goes behind it, and [paws] goes in front, so the
/// paws rest on the edge. Both fill the demo canvas, and the card's top edge
/// is at [AppTourSize.peekEdge].
class TourGuidePeek extends StatelessWidget {
  const TourGuidePeek({required this.pose, super.key}) : paws = false;

  const TourGuidePeek.paws({required this.pose, super.key}) : paws = true;

  final TourPeekPose pose;
  final bool paws;

  @override
  Widget build(BuildContext context) {
    if (paws && !pose.pawsOut) {
      return const SizedBox.shrink();
    }
    final picture = SizedBox.fromSize(
      size: AppTourSize.peek,
      child: TourGuidePicture(TourGuideImages.of(context).peek),
    );
    final hidden = AppTourSize.peek.height * (1 - pose.risen);
    final placed = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: AppSpacing.sm,
          top: AppTourSize.peekTop + hidden - pose.lift,
          child: paws
              ? ClipPath(clipper: const _PawClipper(), child: picture)
              : picture,
        ),
      ],
    );
    // She is taller than the card she hides behind, so she is cut off
    // halfway down it and never shows below.
    return paws
        ? placed
        : ClipRect(clipper: const _BehindCardClipper(), child: placed);
  }
}

class _BehindCardClipper extends CustomClipper<Rect> {
  const _BehindCardClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, 0, size.width, AppTourSize.peekEdge + AppSpacing.lg);

  @override
  bool shouldReclip(_BehindCardClipper oldClipper) => false;
}

/// Only the lower part of the two paws, as shares of the picture.
class _PawClipper extends CustomClipper<Path> {
  const _PawClipper();

  static const double _top = 0.9;
  static const List<(double, double)> _paws = [(0.17, 0.36), (0.64, 0.83)];

  @override
  Path getClip(Size size) {
    final path = Path();
    for (final (left, right) in _paws) {
      path.addRect(
        Rect.fromLTRB(
          left * size.width,
          _top * size.height,
          right * size.width,
          size.height,
        ),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(_PawClipper oldClipper) => false;
}
