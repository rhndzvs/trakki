import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_palette.dart';
import 'splash_images.dart';
import 'splash_scene.dart';

enum _Phase { loading, playing, fading, done }

/// Which splash plays, chosen once per app start.
enum _Style {
  /// First launch: the whole animation.
  full,

  /// Every later start: the still logo, then the fade out.
  logo,

  /// Reduce motion: the still logo, with no fade.
  still;

  Duration get duration => switch (this) {
    full => AppSplashMotion.total,
    logo || still => AppSplashMotion.logoHold,
  };
}

/// Plays the splash once over [child], the whole app (DESIGN.md section 10).
///
/// It sits above the router, so its state lasts for the whole app start and
/// navigation never replays it. The app builds and loads its data underneath
/// from the first moment.
class SplashGate extends StatefulWidget {
  const SplashGate({
    required this.onboardingDone,
    required this.child,
    super.key,
  });

  /// False plays the full animation, true the short logo. Null while the
  /// settings are loading. Changes after the splash has started do nothing.
  final bool? onboardingDone;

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
  _Style? _style;
  Timer? _settingsTimeout;

  @override
  void initState() {
    super.initState();
    // Android keeps its own splash up until Flutter's first frame, so holding
    // that frame until the images and the settings are ready means nothing
    // pops in, and neither the wrong splash nor the wrong theme ever shows.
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
    // Reduce motion waits for the settings too: they also hold the theme.
    switch (widget.onboardingDone) {
      case null:
        // Slow or failing settings must not keep the app from opening.
        _settingsTimeout ??= Timer(
          AppSplashMotion.maxSettingsWait,
          () => _start(_reduceMotion ? _Style.still : _Style.logo),
        );
      case _ when _reduceMotion:
        _start(_Style.still);
      case true:
        _start(_Style.logo);
      case false:
        _start(_Style.full);
    }
  }

  void _start(_Style style) {
    _settingsTimeout?.cancel();
    _timeline.duration = style.duration;
    setState(() {
      _style = style;
      _phase = _Phase.playing;
    });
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
              builder: (context, _) => _scene(images),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _scene(SplashImages images) => switch (_style) {
    // Not on screen yet: Android's splash is still up.
    null => SplashScene(images: images, elapsed: Duration.zero),
    _Style.full => SplashScene(
      images: images,
      elapsed: AppSplashMotion.total * _timeline.value,
    ),
    _Style.logo ||
    _Style.still => SplashScene(images: images, elapsed: AppSplashMotion.total),
  };
}
