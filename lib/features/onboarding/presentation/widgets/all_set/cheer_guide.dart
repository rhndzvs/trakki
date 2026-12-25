import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_palette.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../tour/tour_guide_images.dart';
import 'cheer_pose.dart';

/// The celebrating mascot, built from layers that line up, with room above
/// her for the jump.
class CheerGuide extends StatelessWidget {
  const CheerGuide({required this.pose, super.key});

  final CheerPose pose;

  /// The points she squashes from and her arms and shadow turn or shrink
  /// around, as shares of the picture.
  static const FractionalOffset _feet = FractionalOffset(0.5, 0.96);
  static const FractionalOffset _ground = FractionalOffset(0.5, 0.97);
  static const FractionalOffset _leftShoulder = FractionalOffset(0.353, 0.718);
  static const FractionalOffset _rightShoulder = FractionalOffset(0.647, 0.718);

  static const String armLeft = 'guide_cheer_arm_left';
  static const String armRight = 'guide_cheer_arm_right';

  static const List<String> _layers = [
    TourGuideImages.shadow,
    'guide_cheer_base',
    TourGuideImages.eyesHappy,
    TourGuideImages.mouthOpen,
    armLeft,
    armRight,
  ];

  /// Her pictures, bottom layer first.
  static List<ImageProvider> images(BuildContext context) {
    final images = TourGuideImages.of(context);
    return [
      for (final name in _layers) images.standing(name, AppCheerSize.guide),
    ];
  }

  /// Loads every picture early, so none pops in. One that cannot load is
  /// skipped.
  static void precache(BuildContext context) {
    for (final image in images(context)) {
      unawaited(precacheImage(image, context, onError: (_, _) {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final [shadow, base, eyes, mouth, left, right] = [
      for (final (i, image) in images(context).indexed)
        TourGuidePicture(
          image,
          color: _layers[i] == TourGuideImages.shadow
              ? context.colors.mascotShadow
              : null,
        ),
    ];
    final arm = pose.armDegrees * math.pi / 180;

    return SizedBox(
      width: AppCheerSize.guide * AppTourSize.guideAspect,
      height: AppCheerSize.guide + AppCheerSize.jumpRoom,
      child: Padding(
        padding: const EdgeInsets.only(top: AppCheerSize.jumpRoom),
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Opacity(
              opacity: pose.shadow,
              child: Transform.scale(
                scaleX: pose.shadow,
                scaleY: 1,
                alignment: _ground,
                child: shadow,
              ),
            ),
            Transform.translate(
              offset: Offset(0, -pose.lift),
              child: Transform.scale(
                scaleX: pose.scaleX,
                scaleY: pose.scaleY,
                alignment: _feet,
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    base,
                    eyes,
                    mouth,
                    Transform.rotate(
                      angle: arm,
                      alignment: _leftShoulder,
                      child: left,
                    ),
                    Transform.rotate(
                      angle: -arm,
                      alignment: _rightShoulder,
                      child: right,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
