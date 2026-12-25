import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_palette.dart';
import 'splash_images.dart';
import 'splash_scene.dart';

enum _Phase { loading, playing, fading, done }

/// Plays the splash once over [child], the whole app (DESIGN.md section 10).
/// It is the same on every app start. With reduce motion it is the still
/// logo, with no fade.
///
/// It sits above the router, so its state lasts for the whole app start and
/// navigation never replays it. The app builds and loads its data underneath
/// from the first moment.
class SplashGate extends StatefulWidget {
  const SplashGate({
    required this.settingsReady,
    required this.child,
    super.key,
  });

  /// False while the saved settings, which hold the theme, are loading.
  /// Changes after the splash has started do nothing.
  final bool settingsReady;

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with TickerProviderStateMixin {
  // `preserve`: with reduce motion Flutter would otherwise run controllers
  // 20 times faster and cut the still lockup's 0.6 s to almost nothing.
  late final AnimationController _timeline = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_onTimelineStatus);
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AppSplashMotion.fadeOut,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_onFadeStatus);
  late final Animation<double> _opacity = ReverseAnimation(_fade);

  _Phase _phase = _Phase.loading;
  SplashImages? _images;
  bool _reduceMotion = false;
  bool _imagesReady = false;
  bool _firstFrameHeld = true;
  Timer? _settingsTimeout;

  @override
  void initState() {
    super.initState();
    // Android keeps its own splash up until Flutter's first frame, so holding
    // that frame until the images and the settings are ready means nothing
    // pops in, and the wrong theme never shows.
    WidgetsBinding.instance.deferFirstFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_images != null) return;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final images = SplashImages(MediaQuery.devicePixelRatioOf(context));
    _images = images;
    unawaited(
      images.precache(context).whenComplete(() {
        _imagesReady = true;
        _startWhenReady();
      }),
    );
  }

  @override
  void didUpdateWidget(SplashGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    _startWhenReady();
  }

  void _startWhenReady() {
    if (!mounted || !_imagesReady || _phase != _Phase.loading) return;
    if (widget.settingsReady) {
      _start();
    } else {
      // Slow or failing settings must not keep the app from opening.
      _settingsTimeout ??= Timer(AppSplashMotion.maxSettingsWait, _start);
    }
  }

  void _start() {
    _settingsTimeout?.cancel();
    _timeline.duration = _reduceMotion
        ? AppSplashMotion.stillHold
        : AppSplashMotion.total;
    setState(() => _phase = _Phase.playing);
    _releaseFirstFrame();
    // Counts from the first visible frame, not from the end of loading.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _phase == _Phase.playing) _timeline.forward();
    });
  }

  void _releaseFirstFrame() {
    if (!_firstFrameHeld) return;
    _firstFrameHeld = false;
    WidgetsBinding.instance.allowFirstFrame();
  }

  void _onTimelineStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _leave();
  }

  void _onFadeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _finish();
  }

  /// The end of the timeline, or a tap.
  void _leave() {
    if (_phase != _Phase.playing) return;
    _timeline.stop();
    if (_reduceMotion) {
      _finish();
      return;
    }
    setState(() => _phase = _Phase.fading);
    _fade.forward();
  }

  void _finish() {
    setState(() => _phase = _Phase.done);
    _images?.evict();
  }

  @override
  void dispose() {
    _settingsTimeout?.cancel();
    _releaseFirstFrame();
    _timeline.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Keeps the app's state and size while the splash hides it. The intro
        // tour reads this, so it starts only once it can be seen.
        Visibility(
          visible: _phase == _Phase.fading || _phase == _Phase.done,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: widget.child,
        ),
        if (_phase != _Phase.done && images != null) _overlay(images),
      ],
    );
  }

  Widget _overlay(SplashImages images) => BlockSemantics(
    child: Semantics(
      container: true,
      label: 'Trakki',
      child: GestureDetector(
        // Opaque: no tap reaches the app until the splash is gone.
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _leave,
        child: FadeTransition(
          opacity: _opacity,
          child: ColoredBox(
            color: context.colors.surface0,
            child: AnimatedBuilder(
              animation: _timeline,
              builder: (context, _) => SplashScene(
                images: images,
                elapsed: _reduceMotion
                    ? AppSplashMotion.total
                    : AppSplashMotion.total * _timeline.value,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
