import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';

/// The mascot's pictures, decoded at the size they show instead of their
/// full size, which would take several times the memory.
class TourGuideImages {
  const TourGuideImages(this.devicePixelRatio);

  TourGuideImages.of(BuildContext context)
    : this(MediaQuery.devicePixelRatioOf(context));

  static const String folder = 'assets/brand';

  /// The layers of the standing mascot. They share one canvas.
  static const String shadow = 'guide_shadow';
  static const String base = 'guide_base';
  static const String eyesOpen = 'guide_eyes_open';
  static const String eyesHappy = 'guide_eyes_happy';
  static const String mouthSmile = 'guide_mouth_smile';
  static const String mouthOpen = 'guide_mouth_open';
  static const String arm = 'guide_arm';

  static const String _peek = 'guide_peek';

  final double devicePixelRatio;

  /// A layer of the standing mascot drawn [height] dp tall.
  ImageProvider standing(String layer, double height) =>
      _image(layer, height * AppTourSize.guideAspect);

  ImageProvider get peek => _image(_peek, AppTourSize.peek.width);

  ImageProvider _image(String name, double width) => ResizeImage(
    AssetImage('$folder/$name.png'),
    width: (width * devicePixelRatio).ceil(),
  );

  List<ImageProvider> get _all => [
    for (final layer in [shadow, base, eyesOpen, mouthSmile, mouthOpen, arm])
      standing(layer, AppTourSize.welcomeGuide),
    peek,
    for (final layer in [shadow, base, eyesOpen, eyesHappy, mouthSmile, arm])
      standing(layer, AppTourSize.trackGuide),
  ];

  /// Loads every picture early, so none pops in. One that cannot load is
  /// skipped: the tour works without it.
  void precache(BuildContext context) {
    for (final image in _all) {
      unawaited(precacheImage(image, context, onError: (_, _) {}));
    }
  }

  /// Frees the memory once the tour is gone.
  void evict() {
    for (final image in _all) {
      unawaited(image.evict());
    }
  }
}

/// One picture of the mascot, filling the box it gets.
class TourGuidePicture extends StatelessWidget {
  const TourGuidePicture(this.image, {super.key, this.color});

  final ImageProvider image;

  /// Fills the picture's shape with one color as it is drawn, for the ground
  /// shadow on a dark screen. The file itself never changes.
  final Color? color;

  @override
  Widget build(BuildContext context) => Image(
    image: image,
    color: color,
    colorBlendMode: BlendMode.srcIn,
    fit: BoxFit.fill,
    gaplessPlayback: true,
    excludeFromSemantics: true,
    // Without this a picture that failed to load would draw an error box in
    // debug builds.
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );
}
