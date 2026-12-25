import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_palette.dart';
import '../../../../../app/theme/app_spacing.dart';
import 'tour_guide_images.dart';
import 'tour_guide_pose.dart';

/// The mascot standing, [height] dp tall, built from layers that line up.
class TourGuide extends StatelessWidget {
  const TourGuide({required this.pose, required this.height, super.key});

  final TourGuidePose pose;
  final double height;

  /// The point her waving arm turns around, as shares of the picture.
  static const FractionalOffset shoulder = FractionalOffset(0.667, 0.718);

  @override
  Widget build(BuildContext context) {
    final images = TourGuideImages.of(context);
    Widget layer(String name, {Color? color}) =>
        TourGuidePicture(images.standing(name, height), color: color);

    return SizedBox(
      width: height * AppTourSize.guideAspect,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          layer(TourGuideImages.shadow, color: context.colors.mascotShadow),
          Transform.translate(
            offset: Offset(0, -pose.lift),
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                layer(TourGuideImages.base),
                layer(
                  pose.happy
                      ? TourGuideImages.eyesHappy
                      : TourGuideImages.eyesOpen,
                ),
                layer(
                  pose.mouthOpen
                      ? TourGuideImages.mouthOpen
                      : TourGuideImages.mouthSmile,
                ),
                Transform.rotate(
                  angle: pose.armDegrees * math.pi / 180,
                  alignment: shoulder,
                  child: layer(TourGuideImages.arm),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
