import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';

/// The splash pictures, decoded at the size they show instead of their full
/// size, which would take several times the memory.
class SplashImages {
  SplashImages(double devicePixelRatio)
    : _pigWidth = (AppSplashSize.pig * devicePixelRatio).ceil(),
      _lockupWidth = (AppSplashSize.lockup.width * devicePixelRatio).ceil();

  static const String folder = 'assets/brand';
  static const int letterCount = 6;

  final int _pigWidth;
  final int _lockupWidth;

  late final ImageProvider pigOpen = _image('pig_open', _pigWidth);
  late final ImageProvider pigHappy = _image('pig_happy', _pigWidth);
  late final ImageProvider pigArms = _image('pig_arms', _pigWidth);
  late final ImageProvider coin = _image('coin', _pigWidth);
  late final ImageProvider peek = _image('peek', _lockupWidth);
  late final List<ImageProvider> letters = [
    for (var i = 0; i < letterCount; i++) _image('letter_$i', _lockupWidth),
  ];

  List<ImageProvider> get _all => [
    pigOpen,
    pigHappy,
    pigArms,
    coin,
    peek,
    ...letters,
  ];

  static ImageProvider _image(String name, int width) =>
      ResizeImage(AssetImage('$folder/$name.png'), width: width);

  /// Finishes when every image is ready to draw. A picture that cannot load
  /// is skipped: it must never keep the app from opening.
  Future<void> precache(BuildContext context) => Future.wait([
    for (final image in _all) precacheImage(image, context, onError: (_, _) {}),
  ]);

  /// Frees the memory. The splash never shows again in this app start.
  void evict() {
    for (final image in _all) {
      unawaited(image.evict());
    }
  }
}
