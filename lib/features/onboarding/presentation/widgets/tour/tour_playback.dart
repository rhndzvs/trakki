import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_motion.dart';
import 'tour_steps.dart';

/// Plays one tour illustration in a loop and hands its builder a whole step
/// (0 to 100, see [TourSteps]).
///
/// The controller runs only while [active] (the page is current), the splash
/// no longer hides the app, the app is in the foreground, and reduce motion
/// is off. Otherwise it is stopped
/// and rewound, so a page always starts from the beginning when it comes
/// back. With reduce motion on it never runs and the builder always gets
/// the finished frame. There are no timers: the hold is the last part of
/// the controller's own cycle.
class TourPlayback extends StatefulWidget {
  const TourPlayback({required this.active, required this.builder, super.key});

  final bool active;
  final Widget Function(BuildContext context, int step) builder;

  @override
  State<TourPlayback> createState() => _TourPlaybackState();
}

class _TourPlaybackState extends State<TourPlayback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.illustrationCycle,
  );
  late final AppLifecycleListener _lifecycle;
  bool _inForeground = true;
  bool _reduceMotion = false;

  /// False while the splash hides the app (`SplashGate`).
  bool _uncovered = true;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _inForeground = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _inForeground = state == AppLifecycleState.resumed;
        _sync();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _uncovered = Visibility.of(context);
    _sync();
  }

  @override
  void didUpdateWidget(TourPlayback oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final run = widget.active && _uncovered && _inForeground && !_reduceMotion;
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && (_controller.isAnimating || _controller.value != 0)) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion) {
      return widget.builder(context, TourSteps.full);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          widget.builder(context, TourSteps.of(_controller.value)),
    );
  }
}
