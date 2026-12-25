import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';

/// The splash pictures, decoded at the size they show instead of their full
/// size, which would take several times the memory.
class SplashImages {
  SplashImages(double devicePixelRatio)
    : _width = (AppSplashSize.lockup.width * devicePixelRatio).ceil();

  static const String folder = 'assets/brand';
  static const int letterCount = 6;

  final int _width;

  late final ImageProvider peek = _image('peek');
  late final List<ImageProvider> letters = [
    for (var i = 0; i < letterCount; i++) _image('letter_$i'),
  ];

  List<ImageProvider> get _all => [peek, ...letters];

  ImageProvider _image(String name) =>
      ResizeImage(AssetImage('$folder/$name.png'), width: _width);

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
