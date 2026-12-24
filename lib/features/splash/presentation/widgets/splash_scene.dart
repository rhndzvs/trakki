import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import 'splash_images.dart';

/// One moment of the splash (DESIGN.md section 10). At zero nothing is on
/// screen, like the native splash; at [AppSplashMotion.total] it is the
/// finished lockup.
class SplashScene extends StatelessWidget {
  const SplashScene({required this.images, required this.elapsed, super.key});

  final SplashImages images;
  final Duration elapsed;

  /// 0 before [start], 1 after [end].
  double _progress(Duration start, Duration end) {
    final done = (elapsed - start).inMicroseconds;
    return (done / (end - start).inMicroseconds).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (elapsed < AppSplashMotion.pigOutEnd)
        _centered(
          const Size.square(AppSplashSize.pig),
          _standingPig(MediaQuery.sizeOf(context).height),
        ),
      if (elapsed >= AppSplashMotion.peekStart)
        _centered(AppSplashSize.lockup, _lockup()),
    ],
  );

  /// Keeps its size on a window smaller than the picture.
  Widget _centered(Size size, Widget child) => OverflowBox(
    minWidth: 0,
    minHeight: 0,
    maxWidth: double.infinity,
    maxHeight: double.infinity,
    child: SizedBox.fromSize(size: size, child: child),
  );

  Widget _standingPig(double screenHeight) {
    final enter = AppSplashMotion.pigInCurve.transform(
      _progress(Duration.zero, AppSplashMotion.pigInEnd),
    );
    final fall = AppSplashMotion.coinCurve.transform(
      _progress(AppSplashMotion.coinStart, AppSplashMotion.coinLand),
    );
    final hop = _progress(AppSplashMotion.hopStart, AppSplashMotion.hopEnd);
    final out = _progress(
      AppSplashMotion.pigOutStart,
      AppSplashMotion.pigOutEnd,
    );
    // This far from the center, a whole canvas is off the screen: above it
    // for the coin, below it for the pig.
    final offScreen = (screenHeight + AppSplashSize.pig) / 2;
    final hopHeight = AppSplashSize.hop * math.sin(math.pi * hop);
    final happy = elapsed >= AppSplashMotion.coinLand;

    return Opacity(
      opacity: 1 - out,
      child: Transform.scale(
        scale: 1 - (1 - AppSplashSize.pigOutScale) * out,
        child: Transform.translate(
          offset: Offset(0, offScreen * (1 - enter) - hopHeight),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              _SplashImage(happy ? images.pigHappy : images.pigOpen),
              // Not before its fall: it would ride in with the pig.
              if (elapsed >= AppSplashMotion.coinStart)
                Transform.translate(
                  offset: Offset(0, -offScreen * (1 - fall)),
                  child: _SplashImage(images.coin),
                ),
              _SplashImage(images.pigArms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lockup() {
    final rise = AppSplashMotion.peekCurve.transform(
      _progress(AppSplashMotion.peekStart, AppSplashMotion.peekEnd),
    );
    final hidden = AppSplashSize.lockup.height * AppSplashSize.peekClip;

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ClipRect(
          clipper: const _PeekClipper(),
          child: Transform.translate(
            offset: Offset(0, hidden * (1 - rise)),
            child: _SplashImage(images.peek),
          ),
        ),
        for (final (i, letter) in images.letters.indexed) _letter(i, letter),
      ],
    );
  }

  Widget _letter(int index, ImageProvider image) {
    final start =
        AppSplashMotion.lettersStart + AppSplashMotion.letterStagger * index;
    final progress = _progress(start, start + AppSplashMotion.letterDuration);
    final rise = AppSplashMotion.letterCurve.transform(progress);
    return Opacity(
      // Solid by halfway, so the bounce at the end is easy to see.
      opacity: math.min(1, progress * 2),
      child: Transform.translate(
        offset: Offset(0, AppSplashSize.letterRise * (1 - rise)),
        child: _SplashImage(image),
      ),
    );
  }
}

class _SplashImage extends StatelessWidget {
  const _SplashImage(this.image);

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Image(
    image: image,
    fit: BoxFit.fill,
    gaplessPlayback: true,
    excludeFromSemantics: true,
    // Without this a picture that failed to load would draw an error box in
    // debug builds.
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );
}

class _PeekClipper extends CustomClipper<Rect> {
  const _PeekClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width, size.height * AppSplashSize.peekClip);

  @override
  bool shouldReclip(_PeekClipper oldClipper) => false;
}
