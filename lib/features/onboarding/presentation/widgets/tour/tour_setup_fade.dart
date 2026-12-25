import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_motion.dart';

/// Shows the [tour] or the [setup] steps, and fades from one into the other
/// when "Get started" opens the first step.
///
/// Only that change fades. Every other one is instant: Skip, going back to
/// the tour, and with reduce motion on. While it fades nothing can be tapped,
/// because Continue on the first step sits where "Get started" was, and a
/// double tap would skip the step.
class TourSetupFade extends StatefulWidget {
  const TourSetupFade({
    required this.showTour,
    required this.fromLastPage,
    required this.tour,
    required this.setup,
    super.key,
  });

  final bool showTour;

  /// The tour is, or was left, on its last page, the one with "Get started".
  final bool fromLastPage;

  final Widget tour;
  final Widget setup;

  @override
  State<TourSetupFade> createState() => _TourSetupFadeState();
}

class _TourSetupFadeState extends State<TourSetupFade>
    with SingleTickerProviderStateMixin {
  static const Key _tourKey = ValueKey('tour');
  static const Key _setupKey = ValueKey('setup');

  /// At its end whenever nothing fades.
  late final AnimationController _controller;
  late final CurvedAnimation _setupOpacity;
  late final Animation<double> _tourOpacity;

  bool _fading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppTourMotion.setupFade,
      value: 1,
    )..addStatusListener(_onStatus);
    _setupOpacity = CurvedAnimation(
      parent: _controller,
      curve: AppTourMotion.setupFadeCurve,
    );
    _tourOpacity = ReverseAnimation(_setupOpacity);
  }

  /// The tour has faded out: take it away.
  void _onStatus(AnimationStatus status) {
    if (status.isCompleted && _fading) {
      setState(() => _fading = false);
    }
  }

  @override
  void didUpdateWidget(TourSetupFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showTour == oldWidget.showTour) return;
    _fading =
        !widget.showTour &&
        widget.fromLastPage &&
        !MediaQuery.disableAnimationsOf(context);
    if (_fading) {
      unawaited(_controller.forward(from: 0));
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _setupOpacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: _fading,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (widget.showTour || _fading)
          FadeTransition(
            key: _tourKey,
            opacity: widget.showTour ? kAlwaysCompleteAnimation : _tourOpacity,
            child: ExcludeSemantics(
              excluding: !widget.showTour,
              child: widget.tour,
            ),
          ),
        if (!widget.showTour)
          FadeTransition(
            key: _setupKey,
            opacity: _setupOpacity,
            child: widget.setup,
          ),
      ],
    ),
  );
}
